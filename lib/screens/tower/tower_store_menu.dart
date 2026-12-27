// The merchant's store as a menu of goods (v2.10.137, the user's rule of
// 3 December 2026: one choice a screen). Each good is one line (its picture,
// its name, its price); a tap opens that good's own pop-in: an item or a
// boon says what it is and asks Buy / Back, the smith asks which die, then
// which face. Nothing is bought from the menu itself.
import 'dart:math' show min;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/dice_faces.dart' show skillDisplayName;
import '../../data/tower/tower_coin_sink.dart' show TowerSmithFace;
import '../../data/tower/tower_one_choice.dart';
import '../../data/tower/tower_rare_merchants.dart' show towerTrueCutHones;
import '../../gamedata/db_schema.dart' show itemsSchema;
import '../../providers/game_db_providers.dart' show localizedDbProvider;
import '../../data/tower/tower_stranger.dart' show towerBloodShare;
import '../../data/tower/tower_tables.dart' show towerSalveShare;
import '../../l10n/app_locale.dart' show appLanguageProvider;
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../utils/pixel_icons/item_icons.dart' show ItemIcons;
import '../../utils/pixel_icons/pixel_icon.dart' show PixelIcon;
import '../../widgets/ink_confirm.dart';
import '../../widgets/ink_panel.dart';
import '../../widgets/die_skins.dart' show diePlateOf;
import '../../widgets/pixel_glyph.dart';
import 'ink/ink_palette.dart';
import 'tower_blood_picker.dart';
import 'tower_face_disc.dart' show towerFaceLine;
import 'tower_offer_view.dart' show towerDieName;
import 'tower_store_refusal.dart';

/// A die the smith can work on: its place in the hero's dice (towerSmithDiceOf)
/// and its name.
typedef TowerSmithDie = ({int index, String name});

String _fill(WidgetRef ref, String key, Map<String, Object> values) {
  var text = tr(ref, key);
  values.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
  return text;
}

/// The goods of an open store, one line each.
class TowerStoreMenu extends ConsumerWidget {
  const TowerStoreMenu({
    super.key,
    required this.goods,
    required this.wallet,
    this.onBuy,
    this.onBuyExtra,
    this.onSmith,
    this.smithDice = const [],
    this.smithFaces,
    this.smithSkills,
    this.onBlood,
    this.onTrueCut,
  });

  final List<TowerStoreGood> goods;
  final int wallet;

  /// Buys the stock or the first boon by its id ('salve', 'potions', 'boon').
  final void Function(String id)? onBuy;

  /// Buys the next extra boon (the coin sink).
  final VoidCallback? onBuyExtra;

  /// Hones face [face] of die [dieIndex] (the coin sink's smith).
  final void Function(int dieIndex, int face)? onSmith;
  final List<TowerSmithDie> smithDice;
  final List<TowerSmithFace> Function(int dieIndex)? smithFaces;

  /// The skill each face of a die holds, by face index (towerSmithSkillsOf):
  /// the face is named by it.
  final Map<String, String> Function(int dieIndex)? smithSkills;

  /// The Hooded Stranger's blood price (rules 19): face [face] of die
  /// [dieIndex] honed, paid in max health (towerBloodHone); its die and
  /// face picked as the smith's.
  final void Function(int dieIndex, int face)? onBlood;

  /// The dice seller's true cut (rules 23): face [face] of die [dieIndex]
  /// honed twice (towerTrueCut); its die and face picked as the smith's.
  final void Function(int dieIndex, int face)? onTrueCut;

  String _name(WidgetRef ref, TowerStoreGood g) => switch (g.kind) {
        TowerStoreGoodKind.salve => tr(ref, 'tower_merchant_salve'),
        TowerStoreGoodKind.potions => tr(ref, 'tower_merchant_potions'),
        TowerStoreGoodKind.boon => tr(ref, 'tower_merchant_boon'),
        TowerStoreGoodKind.extraBoon => tr(ref, 'tower_merchant_extra_boon'),
        TowerStoreGoodKind.smith => tr(ref, 'tower_merchant_smith'),
        // The Hooded Stranger's wares (minimal rows, Core's hooks: UX-2
        // draws them, Narrative words them).
        _ => tr(ref, 'tower_ware_${g.id}'),
      };

  String _text(WidgetRef ref, TowerStoreGood g) => switch (g.kind) {
        TowerStoreGoodKind.salve => _fill(ref, 'tower_merchant_salve_text', {
            'n': (towerSalveShare * 100).round(),
          }),
        TowerStoreGoodKind.potions =>
          _fill(ref, 'tower_merchant_potions_text', {
            'n': g.amount,
          }),
        TowerStoreGoodKind.boon ||
        TowerStoreGoodKind.extraBoon =>
          tr(ref, 'tower_merchant_boon_text'),
        TowerStoreGoodKind.smith => tr(ref, 'tower_merchant_smith_text'),
        // No card to give a hero who already carries one: the ware alone.
        TowerStoreGoodKind.rareCard when g.cardId == null => tr(
            ref,
            'tower_ware_rare_desc',
          ),
        TowerStoreGoodKind.rareCard =>
          '${tr(ref, 'tower_rare_${g.cardId}_name')}'
              ' · ${tr(ref, 'tower_ware_rare_desc')}',
        TowerStoreGoodKind.bloodPrice => _fill(ref, 'tower_ware_blood_desc', {
            'n': (towerBloodShare * 100).round(),
          }),
        // A rare merchant's Relic, Sigil or die (rules 23): its name first.
        TowerStoreGoodKind.rareWare when g.cardId != null =>
          '${_cardName(ref, g.cardId!)}'
              ' · ${_fill(ref, 'tower_ware_${g.id}_desc', {'n': g.amount})}',
        _ => _fill(ref, 'tower_ware_${g.id}_desc', {'n': g.amount}),
      };

  /// The name of the piece of gear or the die [id] a rare ware is.
  String _cardName(WidgetRef ref, String id) {
    final item = ref.watch(localizedDbProvider(itemsSchema)).value?[id];
    if (item is Map) return '${item['itemName'] ?? id}';
    return towerDieName(ref, id);
  }

  String _price(WidgetRef ref, int n) => _fill(
        ref,
        n == 1 ? 'tower_merchant_price_one' : 'tower_merchant_price',
        {'n': n},
      );

  /// What [g] costs: its coins, or the Stranger's blood price in max health.
  String _cost(WidgetRef ref, TowerStoreGood g) =>
      g.kind == TowerStoreGoodKind.bloodPrice
          ? _fill(ref, 'tower_merchant_blood_price', {'n': g.healthCost})
          : _price(ref, g.price);

  Widget _picture(TowerStoreGood g) => switch (g.kind) {
        TowerStoreGoodKind.salve => PixelIcon(
            ItemIcons.pathFor('salve'),
            size: IconSize.s32,
          ),
        TowerStoreGoodKind.potions => PixelIcon(
            ItemIcons.pathFor('potion_bundle'),
            size: IconSize.s32,
          ),
        TowerStoreGoodKind.smith => const Icon(
            Icons.hardware,
            size: IconSize.s32,
            color: inkPaper,
          ),
        TowerStoreGoodKind.rareCard => const PixelGlyph(
            PixelGlyphs.towerWareRare32,
            size: IconSize.s32,
          ),
        TowerStoreGoodKind.sealedGear => const PixelGlyph(
            PixelGlyphs.towerWareSealed32,
            size: IconSize.s32,
          ),
        TowerStoreGoodKind.weatherCharm => const PixelGlyph(
            PixelGlyphs.towerWareCharm32,
            size: IconSize.s32,
          ),
        TowerStoreGoodKind.mapScrap => const PixelGlyph(
            PixelGlyphs.towerWareMap32,
            size: IconSize.s32,
          ),
        TowerStoreGoodKind.bloodPrice => const PixelGlyph(
            PixelGlyphs.towerWareBlood32,
            size: IconSize.s32,
          ),
        // A rare merchant's ware (rules 23, v2.10.408): the picture the game
        // already draws for it when there is one (the relic's and the
        // Sigil's item, the mastery die's plate, a die for the clan's), else
        // Art's own (the Scribe's three, the two knots, the candle's end).
        TowerStoreGoodKind.rareWare => _rarePicture(g),
        // The Knot-Mender's two knots on one face (towerTrueCut).
        TowerStoreGoodKind.trueCut => const PixelGlyph(
            PixelGlyphs.towerWareDiceCut32,
            size: IconSize.s32,
          ),
        _ => const PixelGlyph(PixelGlyphs.towerBoon32, size: IconSize.s32),
      };

  Widget _rarePicture(TowerStoreGood g) {
    final card = g.cardId;
    if (card != null && ItemIcons.allIds.contains(card)) {
      return PixelIcon(ItemIcons.pathFor(card), size: IconSize.s32);
    }
    if (g.id == 'dice_mastery' || g.id == 'dice_clan') {
      return SizedBox.square(
        dimension: IconSize.s32,
        child: Image.asset(
          diePlateOf(card) ?? 'assets/visuals/dice/die_d6_cutpaper_44.png',
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, __, ___) =>
              const PixelGlyph(PixelGlyphs.towerBoon32, size: IconSize.s32),
        ),
      );
    }
    final glyph = switch (g.id) {
      'skill_fuse' => PixelGlyphs.towerWareSkillFuse32,
      'skill_rank' => PixelGlyphs.towerWareSkillRank32,
      'skill_fresh' => PixelGlyphs.towerWareSkillFresh32,
      'dice_cut' => PixelGlyphs.towerWareDiceCut32,
      'relic_light' => PixelGlyphs.towerWareRelicLight32,
      _ => PixelGlyphs.towerBoon32,
    };
    return PixelGlyph(glyph, size: IconSize.s32);
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    TowerStoreGood g,
  ) async {
    if (g.kind == TowerStoreGoodKind.smith) return _smith(context, ref, g);
    if (g.kind == TowerStoreGoodKind.bloodPrice) {
      return _blood(context, ref, g);
    }
    if (g.kind == TowerStoreGoodKind.trueCut) {
      return _smith(context, ref, g, cut: true);
    }
    final pick = await showInkChoice<bool>(
      context,
      dialogKey: Key('tower_good_dialog_${g.id}'),
      title: '${_name(ref, g)} · ${_cost(ref, g)}',
      body: g.affordable
          ? _text(ref, g)
          : '${_text(ref, g)}\n\n${tr(ref, towerStallRefusalKey(g, wallet))}',
      back: tr(ref, 'tower_merchant_back'),
      choices: [
        InkChoice(
          value: true,
          key: const Key('tower_good_buy'),
          enabled: g.affordable,
          label: tr(ref, 'tower_merchant_buy'),
        ),
      ],
    );
    if (pick != true) return;
    if (g.kind == TowerStoreGoodKind.extraBoon) {
      onBuyExtra?.call();
    } else {
      onBuy?.call(g.id);
    }
  }

  /// The blood price: one ink sheet for the die and the face (v2.10.273).
  Future<void> _blood(
    BuildContext context,
    WidgetRef ref,
    TowerStoreGood g,
  ) async {
    if (smithDice.isEmpty || smithFaces == null) return;
    final pick = await showTowerBloodPicker(
      context,
      title: _name(ref, g),
      price: _cost(ref, g),
      dice: smithDice,
      faces: smithFaces!,
      skills: smithSkills,
    );
    if (pick != null) onBlood?.call(pick.die, pick.face);
  }

  Future<void> _smith(
    BuildContext context,
    WidgetRef ref,
    TowerStoreGood g, {
    bool blood = false,
    bool cut = false,
  }) async {
    if (smithDice.isEmpty || smithFaces == null) return;
    // One die goes straight to its faces.
    TowerSmithDie? die = smithDice.length == 1 ? smithDice.first : null;
    if (die == null) {
      final index = await showInkChoice<int>(
        context,
        dialogKey: const Key('tower_smith_dice'),
        title: '${_name(ref, g)} · ${_cost(ref, g)}',
        body: tr(ref, 'tower_merchant_smith_die'),
        back: tr(ref, 'tower_merchant_back'),
        choices: [
          for (final d in smithDice)
            InkChoice(
              value: d.index,
              key: Key('tower_smith_die_${d.index}'),
              label: d.name,
            ),
        ],
      );
      if (index == null || !context.mounted) return;
      die = smithDice.firstWhere((d) => d.index == index);
    }
    final faces = smithFaces!(die.index);
    final skills = smithSkills?.call(die.index) ?? const <String, String>{};
    final lang = ref.read(appLanguageProvider);
    String line(TowerSmithFace f) {
      final own = towerFaceLine({'type': f.type, 'value': f.value}, lang);
      final skill = skills['${f.face}'] ?? '';
      return skill.isEmpty
          ? own
          : '${skillDisplayName(skill, language: lang)} ($own)';
    }

    final face = await showInkChoice<int>(
      context,
      dialogKey: const Key('tower_smith_faces'),
      title: '${_name(ref, g)} · ${die.name}',
      body: tr(ref, 'tower_merchant_smith_face'),
      back: tr(ref, 'tower_merchant_back'),
      choices: [
        for (final f in faces)
          InkChoice(
            value: f.face,
            key: Key('tower_smith_face_${f.face}'),
            enabled: f.honesLeft > 0 && f.type.isNotEmpty,
            label: '${f.face + 1} · ${line(f)}',
            sub: f.honesLeft > 0
                ? _fill(ref, 'tower_merchant_smith_to', {
                    'from': f.value,
                    'to': f.value +
                        (cut ? min(towerTrueCutHones, f.honesLeft) : 1),
                  })
                : tr(ref, 'tower_merchant_smith_none'),
          ),
      ],
    );
    if (face == null) return;
    (cut
            ? onTrueCut
            : blood
                ? onBlood
                : onSmith)
        ?.call(die.index, face);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Column(
      key: const Key('tower_store_menu'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in goods)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              button: !g.soldOut,
              label: _name(ref, g),
              child: InkWell(
                key: Key('tower_good_${g.id}'),
                onTap: g.soldOut ? null : () => _open(context, ref, g),
                child: InkPanel(
                  dim: g.soldOut,
                  child: Row(
                    children: [
                      _picture(g),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _name(ref, g),
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              g.soldOut
                                  ? tr(
                                      ref,
                                      g.kind == TowerStoreGoodKind.smith
                                          ? 'tower_merchant_smith_sold'
                                          : 'tower_merchant_bought',
                                    )
                                  : _cost(ref, g),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: g.soldOut
                                    ? theme.colorScheme.onSurfaceVariant
                                    : g.affordable
                                        ? inkPaper
                                        // Red for coins short only: a
                                        // good of no use now is grey.
                                        : towerStallShort(g, wallet)
                                            ? inkRed
                                            : inkGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!g.soldOut)
                        const Icon(
                          Icons.chevron_right,
                          size: IconSize.s24,
                          color: inkPaper,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
