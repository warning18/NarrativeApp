import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../combat/sea_beasts.dart';
import '../combat/dice_faces.dart';
import '../combat/encounter.dart';
import '../combat/enemy_affix.dart';
import '../combat/field_anomaly.dart';
import '../combat/ship_battle.dart';
import '../combat/ship_combat.dart';
import '../data/chapter_grid_layout.dart';
import '../data/sail_powers.dart';
import '../models/ally_state.dart';
import '../gamedata/db_schema.dart';
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../providers/aftermath_provider.dart';
import '../providers/combat_active_provider.dart';
import '../providers/combat_settings_provider.dart';
import '../providers/game_config_provider.dart';
import '../providers/game_db_providers.dart';
import '../providers/player_session_provider.dart';
import '../providers/story_providers.dart';
import '../widgets/sea_battlefield.dart';
import '../widgets/ship_widgets.dart';
import 'fight_screen.dart';
import 'ship_battle_panel.dart';
import 'city_chart_screen.dart';
import 'vfx_gallery_screen.dart';
import 'voyage_screen.dart';
import '../widgets/ink_sheet.dart';
import '../theme/icon_sizes.dart';

/// Zone-tier style multipliers offered for a test fight's enemies.
const List<double> _difficulties = [0.75, 1.0, 1.25, 1.5, 2.0];

/// Edit Mode: launches any land fight (one to three enemies, a chapter, a
/// difficulty, an affix, a die, alone, with the party or with any
/// companions added for the test) or any ship
/// battle, as a test. Tests never run permadeath, and the game is put
/// back as it was afterwards unless "Keep what happens" is on.
class FightLabScreen extends ConsumerStatefulWidget {
  const FightLabScreen({super.key});

  @override
  ConsumerState<FightLabScreen> createState() => _FightLabScreenState();
}

class _FightLabScreenState extends ConsumerState<FightLabScreen> {
  final List<String> _enemyIds = [];

  /// Companions added to the fight for the test, recruited or not.
  final List<String> _companionIds = [];
  late int _chapter;
  double _difficulty = 1.0;
  EnemyAffix? _affix;

  /// The ground the test fight is on and the anomaly it is set under
  /// (v1.241); null is the place's own stage and no anomaly.
  FightStage? _stage;
  FieldAnomaly? _anomaly;
  String? _dieId;
  bool _solo = false;
  bool _fullHealth = true;
  bool _keep = false;
  String? _shipId;

  /// The Eel's parts picked for a test battle, within her slots (see
  /// [_buildPartPicker]); null sails her as she is.
  List<String>? _labParts;
  SeaWaters _waters = SeaWaters.open;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _chapter = max(1, chapterOfNode(ref.read(storyPlayProvider).currentNodeId));
  }

  String _enemyName(Map<String, dynamic> enemies, String id) =>
      (enemies[id] as Map<String, dynamic>?)?['enemyName']?.toString() ?? id;

  /// The most companions the party can ever hold: the base size and every
  /// house's bonus (see partyCapacityFor).
  int _mostAllies(Map<String, dynamic> houses) => partyCapacityFor([
    for (final h in houses.values.whereType<Map<String, dynamic>>())
      h['houseID']?.toString() ?? '',
  ], houses);

  String _companionName(Map<String, dynamic> companions, String id) =>
      (companions[id] as Map<String, dynamic>?)?['companionName']?.toString() ??
      id;

  Future<void> _pickEnemy(Map<String, dynamic> enemies) async {
    final picked = await showInkSheet<String>(
      context: context,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: _EnemyPicker(enemies: enemies),
      ),
    );
    if (picked != null && mounted) setState(() => _enemyIds.add(picked));
  }

  Future<void> _pickCompanion(Map<String, dynamic> companions) async {
    final taken = {..._companionIds};
    final picked = await showInkSheet<String>(
      context: context,
      scrollControlled: false,
      builder: (_) => _CompanionPicker(
        companions: {
          for (final e in companions.entries)
            if (!taken.contains(e.key) && e.value is Map<String, dynamic>)
              e.key: e.value as Map<String, dynamic>,
        },
      ),
    );
    if (picked != null && mounted) setState(() => _companionIds.add(picked));
  }

  /// Runs [battle] as a test: the session is prepared (die, party, health)
  /// before and put back after, keeping what happened only when asked.
  /// [resultKey] words the battle's result for the closing note.
  Future<void> _asTest<T>(
    Future<T?> Function() battle,
    String Function(T? result) resultKey,
  ) async {
    if (_running) return;
    setState(() => _running = true);
    final notifier = ref.read(playerSessionProvider.notifier);
    final before = ref.read(playerSessionProvider);
    final outcomeBefore = ref.read(lastFightOutcomeProvider);
    final retreatedBefore = ref.read(lastFightRetreatedProvider);
    var test = before;
    final die = _dieId;
    if (die != null) {
      test = test.copyWith(
        equippedDiceId: die,
        ownedDiceIds: {...before.ownedDiceIds, die}.toList(),
      );
    }
    if (_solo) test = test.copyWith(activeAllyIds: const []);
    // The companions added join the party, recruited for the test when the
    // story has not recruited them yet (put back with the rest below).
    final labAllyIds = <String>{};
    if (_companionIds.isNotEmpty) {
      final companions =
          ref.read(localizedDbProvider(companionsSchema)).value ?? {};
      final races = ref.read(localizedDbProvider(racesSchema)).value ?? {};
      final professions =
          ref.read(localizedDbProvider(professionsSchema)).value ?? {};
      final dice = ref.read(localizedDbProvider(diceSchema)).value ?? {};
      final known = {for (final a in test.recruitedAllies) a.companionId};
      final fresh = <AllyState>[];
      for (final id in _companionIds) {
        if (known.contains(id)) continue;
        labAllyIds.add(id);
        final companion = companions[id] as Map<String, dynamic>?;
        fresh.add(
          AllyState(
            companionId: id,
            currentHealth: AllyState.fullHealthSentinel,
            unlockedSkillIds: companionStarterSkillIds(
              race: races[companion?['raceId']] as Map<String, dynamic>?,
              profession:
                  professions[companion?['professionId']]
                      as Map<String, dynamic>?,
              companion: companion,
              dice: dice,
            ),
          ),
        );
      }
      // The companions picked first, then the party the character has,
      // within the most the camp can ever field.
      final houses = ref.read(localizedDbProvider(housesSchema)).value ?? {};
      final party = <String>{
        ..._companionIds,
        ...test.activeAllyIds,
      }.take(_mostAllies(houses)).toList();
      test = test.copyWith(
        recruitedAllies: [...test.recruitedAllies, ...fresh],
        activeAllyIds: party,
      );
    }
    await notifier.loadSession(test);
    if (_fullHealth) await notifier.healPartyToFull();

    ref.read(combatActiveProvider.notifier).state = true;
    final result = await battle();
    ref.read(combatActiveProvider.notifier).state = false;

    final after = ref.read(playerSessionProvider);
    if (_keep) {
      await notifier.loadSession(
        after.copyWith(
          equippedDiceId: before.equippedDiceId,
          ownedDiceIds: {...before.ownedDiceIds, ...after.ownedDiceIds}
              .where((id) => id != die || before.ownedDiceIds.contains(id))
              .toList(),
          activeAllyIds: before.activeAllyIds,
          recruitedAllies: [
            for (final a in after.recruitedAllies)
              if (!labAllyIds.contains(a.companionId)) a,
          ],
        ),
      );
    } else {
      await notifier.loadSession(before);
      ref.read(lastFightOutcomeProvider.notifier).state = outcomeBefore;
      ref.read(lastFightRetreatedProvider.notifier).state = retreatedBefore;
    }
    if (!mounted) return;
    setState(() => _running = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${tr(ref, resultKey(result))} · '
          '${tr(ref, _keep ? 'fight_lab_kept' : 'fight_lab_restored')}',
        ),
      ),
    );
  }

  Future<void> _runFight(Map<String, dynamic> enemies) => _asTest(
    () => Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FightScreen(
          enemyId: _enemyIds.first,
          enemy: enemies[_enemyIds.first] as Map<String, dynamic>,
          additionalEnemyIds: _enemyIds.skip(1).toList(),
          additionalEnemies: {
            for (final id in _enemyIds.skip(1))
              id: enemies[id] as Map<String, dynamic>,
          },
          modifiers: EncounterModifiers(
            chapter: _chapter,
            difficultyMultiplier: _difficulty,
            forcedAffixes: [if (_affix != null) _affix!],
            forcedStage: _stage,
            forcedAnomaly: forcedFieldAnomaly(_anomaly?.id),
            isTest: true,
          ),
        ),
      ),
    ),
    (won) => won ?? false ? 'fight_lab_fight_won' : 'fight_lab_fight_lost',
  );

  Future<void> _runShip(Map<String, dynamic> enemyShips) async {
    final ships = ref.read(localizedDbProvider(shipsSchema)).value ?? {};
    final parts = ref.read(localizedDbProvider(shipPartsSchema)).value ?? {};
    final companions =
        ref.read(localizedDbProvider(companionsSchema)).value ?? {};
    final races = ref.read(localizedDbProvider(racesSchema)).value ?? {};
    final professions =
        ref.read(localizedDbProvider(professionsSchema)).value ?? {};
    final gameConfig = ref.read(gameConfigProvider).value ?? {};
    final shipId = _shipId ?? enemyShips.keys.first;
    final data = enemyShips[shipId] as Map<String, dynamic>;
    final lang = ref.read(appLanguageProvider);
    final fr = lang == AppLanguage.fr;
    final enemyName =
        (fr ? data['displayName_fr']?.toString() : null) ??
        data['displayName']?.toString() ??
        shipId;
    final chapter = _chapter;
    final labParts = _labParts;
    final waters = _waters;
    // The clock setting is read once for the whole battle: wait for the
    // saved choice rather than the default.
    await ref.read(shipTurnTimerProvider.notifier).loaded;
    if (!mounted) return;

    await _asTest<ShipBattleOutcome>(
      () {
        final session = ref.read(playerSessionProvider);
        final ship =
            ships['rusty_eel'] as Map<String, dynamic>? ??
            (ships.values.isEmpty
                ? const <String, dynamic>{}
                : ships.values.first as Map<String, dynamic>);
        // The parts picked here, or the boat as she is; either way no more
        // than her slots hold (see partsWithinSlots).
        final installed = partsWithinSlots(
          ship: ship,
          parts: parts,
          installedPartIds: labParts ?? session.shipPartIds,
        );
        final sails = battleSailsOf(parts, installed, session.raceId);
        List<ShipCrew> crew() => buildShipCrew(
          session: ref.read(playerSessionProvider),
          companions: companions,
          races: races,
          professions: professions,
          gameConfig: gameConfig,
          youLabel: trFor(lang, 'you_label'),
        );
        return Navigator.of(context).push<ShipBattleOutcome>(
          MaterialPageRoute(
            builder: (pageContext) => Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                title: Text('${trFor(lang, 'fight_lab_title')} · $enemyName'),
              ),
              body: ShipBattlePanel(
                placeCrew: true,
                player: buildPlayerShip(
                  ship: ship,
                  parts: parts,
                  installedPartIds: installed,
                  currentHull: -1,
                ),
                enemy: buildEnemyShip(data),
                shipName: trFor(lang, 'boat_title'),
                enemyName: enemyName,
                enemyShipId: shipId,
                crew: crew(),
                foresight: sails.foresight,
                windKnot: sails.windKnot,
                random: Random(),
                boarding: boardingProfileFor(data),
                chapter: chapter,
                buildCrew: crew,
                isTest: true,
                turnSeconds: ref.read(shipTurnTimerProvider)
                    ? shipTurnSeconds(
                        ship: ship,
                        parts: parts,
                        installedPartIds: installed,
                      )
                    : null,
                habit: habitFromName(data['habit']?.toString()),
                // A sea beast fights as one here too (see sea_beasts.dart).
                beast: isBeastRecord(data)
                    ? BeastProfile.fromRecord(data)
                    : null,
                waters: waters,
                onFinished: (outcome) => Navigator.of(pageContext).pop(outcome),
              ),
            ),
          ),
        );
      },
      (outcome) => outcome == null
          ? 'fight_lab_ship_lost'
          : outcome.fled
          ? 'fight_lab_ship_fled'
          : outcome.escaped
          ? 'fight_lab_ship_escaped'
          : outcome.won
          ? 'fight_lab_ship_won'
          : 'fight_lab_ship_lost',
    );
  }

  /// The Eel's record in ships.json (the first ship, failing that).
  Map<String, dynamic> _labShip() {
    final ships =
        ref.read(localizedDbProvider(shipsSchema)).value ??
        const <String, dynamic>{};
    return ships['rusty_eel'] as Map<String, dynamic>? ??
        (ships.values.isEmpty
            ? const <String, dynamic>{}
            : ships.values.first as Map<String, dynamic>);
  }

  /// The Eel's parts for a test battle, slot by slot: each slot type
  /// holds only as many as she has slots for (two guns, one shield, one
  /// fitting, one sail), and picking one more takes off the oldest.
  Widget _buildPartPicker(bool fr) {
    final parts =
        ref.watch(localizedDbProvider(shipPartsSchema)).value ??
        const <String, dynamic>{};
    final ship = _labShip();
    final picked = _labParts!;
    final theme = Theme.of(context);
    String slotOf(String id) =>
        (parts[id] as Map<String, dynamic>?)?['slotType']?.toString() ?? '';
    return Column(
      key: const Key('fight_lab_parts'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final slot in slotTypeOptions)
          if (slotCapacity(ship, slot) > 0) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Text(
                '${shipSlotLabel(ref, slot)} · '
                '${tr(ref, 'slots_filled').replaceAll('{used}', '${picked.where((id) => slotOf(id) == slot).length}').replaceAll('{cap}', '${slotCapacity(ship, slot)}')}',
                style: theme.textTheme.labelMedium,
              ),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final id in parts.keys)
                  if (slotOf(id) == slot)
                    FilterChip(
                      key: Key('fight_lab_part_$id'),
                      label: Text(
                        shipPartName(parts[id] as Map<String, dynamic>, fr),
                      ),
                      selected: picked.contains(id),
                      onSelected: (on) => setState(() {
                        final next = List<String>.of(picked)..remove(id);
                        if (on) {
                          final same = next.where((p) => slotOf(p) == slot);
                          if (same.length >= slotCapacity(ship, slot)) {
                            next.remove(same.first);
                          }
                          next.add(id);
                        }
                        _labParts = next;
                      }),
                    ),
              ],
            ),
          ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final enemies =
        ref.watch(localizedDbProvider(enemiesSchema)).value ??
        const <String, dynamic>{};
    final dice =
        ref.watch(localizedDbProvider(diceSchema)).value ??
        const <String, dynamic>{};
    final companions =
        ref.watch(localizedDbProvider(companionsSchema)).value ??
        const <String, dynamic>{};
    final houses =
        ref.watch(localizedDbProvider(housesSchema)).value ??
        const <String, dynamic>{};
    final enemyShips =
        ref.watch(localizedDbProvider(enemyShipsSchema)).value ??
        const <String, dynamic>{};
    final session = ref.watch(playerSessionProvider);
    final lang = ref.watch(appLanguageProvider);
    final fr = lang == AppLanguage.fr;
    final theme = Theme.of(context);
    final diceIds = dice.keys.toList()..sort();
    final shipIds = enemyShips.keys.toList()..sort();

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(title, style: theme.textTheme.titleMedium),
    );

    return Scaffold(
      appBar: AppBar(title: Text(tr(ref, 'fight_lab_title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(tr(ref, 'fight_lab_intro'), style: theme.textTheme.bodySmall),
          ListTile(
            key: const Key('fight_lab_effects'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.auto_awesome),
            title: Text(tr(ref, 'fight_lab_effects')),
            subtitle: Text(tr(ref, 'fight_lab_effects_desc')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const VfxGalleryScreen())),
          ),
          ListTile(
            key: const Key('fight_lab_city'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.location_city),
            title: Text(tr(ref, 'fight_lab_city')),
            subtitle: Text(tr(ref, 'fight_lab_city_desc')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CityChartScreen(preview: true),
              ),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr(ref, 'fight_lab_keep')),
            subtitle: Text(tr(ref, 'fight_lab_keep_desc')),
            value: _keep,
            onChanged: (v) => setState(() => _keep = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr(ref, 'fight_lab_full_health')),
            value: _fullHealth,
            onChanged: (v) => setState(() => _fullHealth = v),
          ),
          Text(
            '${tr(ref, 'chapter_label')} $_chapter',
            style: theme.textTheme.labelLarge,
          ),
          Slider(
            value: _chapter.toDouble(),
            min: 1,
            max: 7,
            divisions: 6,
            label: '$_chapter',
            onChanged: (v) => setState(() => _chapter = v.round()),
          ),

          // ---- Land fight --------------------------------------------
          section(tr(ref, 'fight_lab_land_section')),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (var i = 0; i < _enemyIds.length; i++)
                InputChip(
                  label: Text(_enemyName(enemies, _enemyIds[i])),
                  onDeleted: () => setState(() => _enemyIds.removeAt(i)),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: IconSize.s16),
                label: Text(tr(ref, 'fight_lab_add_enemy')),
                onPressed: _enemyIds.length >= 3 || enemies.isEmpty
                    ? null
                    : () => _pickEnemy(enemies),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            tr(ref, 'fight_lab_difficulty'),
            style: theme.textTheme.labelLarge,
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final d in _difficulties)
                ChoiceChip(
                  label: Text('×$d'),
                  selected: _difficulty == d,
                  onSelected: (_) => setState(() => _difficulty = d),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(tr(ref, 'fight_lab_affix'), style: theme.textTheme.labelLarge),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(tr(ref, 'fight_lab_none')),
                selected: _affix == null,
                onSelected: (_) => setState(() => _affix = null),
              ),
              for (final affix in EnemyAffix.values)
                ChoiceChip(
                  label: Text(tr(ref, affixLabelKey(affix))),
                  selected: _affix == affix,
                  onSelected: (_) => setState(() => _affix = affix),
                ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<FightStage?>(
            key: const Key('fight_lab_stage'),
            initialValue: _stage,
            isExpanded: true,
            decoration: InputDecoration(labelText: tr(ref, 'stage_lab_label')),
            items: [
              DropdownMenuItem<FightStage?>(
                value: null,
                child: Text(tr(ref, 'stage_lab_place')),
              ),
              for (final stage in FightStage.values)
                DropdownMenuItem<FightStage?>(
                  value: stage,
                  child: Text(tr(ref, 'stage_${stage.name}')),
                ),
            ],
            onChanged: (v) => setState(() => _stage = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<FieldAnomaly?>(
            key: const Key('fight_lab_anomaly'),
            initialValue: _anomaly,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: tr(ref, 'anomaly_lab_label'),
            ),
            items: [
              DropdownMenuItem<FieldAnomaly?>(
                value: null,
                child: Text(tr(ref, 'anomaly_lab_none')),
              ),
              for (final anomaly in fieldAnomalies)
                DropdownMenuItem<FieldAnomaly?>(
                  value: anomaly,
                  child: Text(tr(ref, 'anomaly_${anomaly.id}')),
                ),
            ],
            onChanged: (v) => setState(() => _anomaly = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            key: ValueKey('die_${_dieId ?? ''}'),
            initialValue: _dieId,
            isExpanded: true,
            decoration: InputDecoration(labelText: tr(ref, 'fight_lab_die')),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(
                  '${tr(ref, 'fight_lab_equipped_die')}: ${dieDisplayName(session.equippedDiceId ?? 'starter_die', language: lang)}',
                ),
              ),
              for (final id in diceIds)
                DropdownMenuItem<String?>(
                  value: id,
                  child: Text(dieDisplayName(id, language: lang)),
                ),
            ],
            onChanged: (v) => setState(() => _dieId = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr(ref, 'fight_lab_solo')),
            subtitle: Text(
              session.activeAllyIds.isEmpty
                  ? tr(ref, 'fight_lab_no_party')
                  : '${tr(ref, 'fight_lab_party')}: ${session.activeAllyIds.length}',
            ),
            value: _solo,
            onChanged: (v) => setState(() => _solo = v),
          ),
          Text(
            tr(ref, 'fight_lab_companions'),
            style: theme.textTheme.labelLarge,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final id in _companionIds)
                InputChip(
                  key: Key('fight_lab_companion_$id'),
                  label: Text(_companionName(companions, id)),
                  onDeleted: () => setState(() => _companionIds.remove(id)),
                ),
              ActionChip(
                key: const Key('fight_lab_add_companion'),
                avatar: const Icon(Icons.group_add, size: IconSize.s16),
                label: Text(tr(ref, 'fight_lab_add_companion')),
                onPressed:
                    _companionIds.length >= companions.length ||
                        _companionIds.length >= _mostAllies(houses) ||
                        companions.isEmpty
                    ? null
                    : () => _pickCompanion(companions),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 12),
            child: Text(
              tr(ref, 'fight_lab_companions_desc'),
              style: theme.textTheme.bodySmall,
            ),
          ),
          FilledButton.icon(
            key: const Key('fight_lab_start_fight'),
            onPressed: _enemyIds.isEmpty || _running
                ? null
                : () => _runFight(enemies),
            icon: const Icon(Icons.sports_martial_arts),
            label: Text(tr(ref, 'fight_lab_start_fight')),
          ),

          // ---- Ship battle -------------------------------------------
          section(tr(ref, 'fight_lab_ship_section')),
          if (shipIds.isNotEmpty)
            DropdownButtonFormField<String>(
              key: ValueKey('ship_${_shipId ?? ''}'),
              initialValue: _shipId ?? shipIds.first,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: tr(ref, 'fight_lab_enemy_ship'),
              ),
              items: [
                for (final id in shipIds)
                  DropdownMenuItem(
                    value: id,
                    child: Text(() {
                      final ship = enemyShips[id] as Map<String, dynamic>;
                      final name =
                          (fr ? ship['displayName_fr']?.toString() : null) ??
                          ship['displayName']?.toString() ??
                          id;
                      final ch = (ship['minChapter'] as num?)?.toInt();
                      return ch == null
                          ? name
                          : '$name · ${tr(ref, 'chapter_label')} $ch';
                    }()),
                  ),
              ],
              onChanged: (v) => setState(() => _shipId = v),
            ),
          DropdownButtonFormField<SeaWaters>(
            key: const Key('fight_lab_waters'),
            initialValue: _waters,
            isExpanded: true,
            decoration: InputDecoration(labelText: tr(ref, 'fight_lab_waters')),
            items: [
              for (final w in SeaWaters.values)
                DropdownMenuItem(
                  value: w,
                  child: Text(tr(ref, 'sea_waters_${w.name}')),
                ),
            ],
            onChanged: (v) => setState(() => _waters = v ?? SeaWaters.open),
          ),
          SwitchListTile(
            key: const Key('fight_lab_pick_parts'),
            contentPadding: EdgeInsets.zero,
            title: Text(tr(ref, 'fight_lab_all_parts')),
            subtitle: Text(tr(ref, 'fight_lab_all_parts_desc')),
            value: _labParts != null,
            onChanged: (v) => setState(() {
              final ship = _labShip();
              final parts =
                  ref.read(localizedDbProvider(shipPartsSchema)).value ??
                  const <String, dynamic>{};
              _labParts = v
                  ? partsWithinSlots(
                      ship: ship,
                      parts: parts,
                      installedPartIds: ref
                          .read(playerSessionProvider)
                          .shipPartIds,
                    )
                  : null;
            }),
          ),
          if (_labParts != null) _buildPartPicker(fr),
          FilledButton.icon(
            key: const Key('fight_lab_start_ship'),
            onPressed: shipIds.isEmpty || _running
                ? null
                : () => _runShip(enemyShips),
            icon: const Icon(Icons.sailing),
            label: Text(tr(ref, 'fight_lab_start_ship')),
          ),
        ],
      ),
    );
  }
}

/// Every enemy, searchable, grouped by the chapter it first appears in.
class _EnemyPicker extends ConsumerStatefulWidget {
  const _EnemyPicker({required this.enemies});

  final Map<String, dynamic> enemies;

  @override
  ConsumerState<_EnemyPicker> createState() => _EnemyPickerState();
}

class _EnemyPickerState extends ConsumerState<_EnemyPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final entries =
        widget.enemies.entries
            .where((e) => e.value is Map<String, dynamic>)
            .map((e) => MapEntry(e.key, e.value as Map<String, dynamic>))
            .where((e) {
              if (_query.isEmpty) return true;
              final q = _query.toLowerCase();
              return e.key.toLowerCase().contains(q) ||
                  (e.value['enemyName']?.toString().toLowerCase().contains(q) ??
                      false);
            })
            .toList()
          ..sort((a, b) {
            final ca = (a.value['minChapter'] as num?)?.toInt() ?? 1;
            final cb = (b.value['minChapter'] as num?)?.toInt() ?? 1;
            if (ca != cb) return ca.compareTo(cb);
            return (a.value['enemyName']?.toString() ?? a.key).compareTo(
              b.value['enemyName']?.toString() ?? b.key,
            );
          });
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            autofocus: false,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: tr(ref, 'fight_lab_search_enemy'),
            ),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final e in entries)
                ListTile(
                  dense: true,
                  title: Text(e.value['enemyName']?.toString() ?? e.key),
                  subtitle: Text(
                    '${tr(ref, 'chapter_label')} ${(e.value['minChapter'] as num?)?.toInt() ?? 1} · '
                    '${tr(ref, 'hp_label')} ${e.value['maxHealth']} · '
                    '${tr(ref, 'damage_label')} ${e.value['damage']}',
                  ),
                  trailing: Text(
                    e.key,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  onTap: () => Navigator.of(context).pop(e.key),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Every companion not yet added to the test fight, with their race and
/// profession.
class _CompanionPicker extends ConsumerWidget {
  const _CompanionPicker({required this.companions});

  final Map<String, Map<String, dynamic>> companions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final races = ref.watch(localizedDbProvider(racesSchema)).value ?? {};
    final professions =
        ref.watch(localizedDbProvider(professionsSchema)).value ?? {};
    String nameOf(Map<String, dynamic> db, Object? id, String key) =>
        (db[id] as Map<String, dynamic>?)?[key]?.toString() ?? '';
    return ListView(
      shrinkWrap: true,
      children: [
        for (final e in companions.entries)
          ListTile(
            key: Key('fight_lab_pick_${e.key}'),
            title: Text(e.value['companionName']?.toString() ?? e.key),
            subtitle: Text(
              [
                nameOf(races, e.value['raceId'], 'raceName'),
                nameOf(professions, e.value['professionId'], 'professionName'),
              ].where((t) => t.isNotEmpty).join(' · '),
            ),
            onTap: () => Navigator.of(context).pop(e.key),
          ),
      ],
    );
  }
}
