import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_info.dart';
import '../data/map_themes.dart';
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../providers/app_mode_provider.dart';
import '../providers/combat_settings_provider.dart';
import '../providers/companion_name_provider.dart';
import '../providers/github_push_provider.dart';
import '../providers/map_theme_provider.dart';
import '../providers/palette_provider.dart';
import '../providers/permadeath_provider.dart';
import '../providers/theme_mode_provider.dart';
import '../providers/tutorial_provider.dart';
import '../providers/update_checker.dart';
import '../providers/voice_settings_provider.dart';
import '../widgets/elevenlabs_voice_settings.dart';
import '../feedback/feedback_notes.dart' show feedbackEnabledProvider;
import '../widgets/slow_frames_settings.dart';
import 'intro_screen.dart';
import 'playthrough_simulator_screen.dart';
import '../theme/icon_sizes.dart';
import '../widgets/whole_word_text.dart';
import 'tower/tower_armour_try.dart';
import '../tutorial/practice_fight.dart' show forgetPracticeOffers;
import 'tower/tower_discovery.dart';
import 'tower/tower_fire_bare.dart' show towerFireBagSeen, towerFireSkySeen;
import 'tower/tower_offer_view.dart' show towerCardTakenId;
import 'tower/tower_motion.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _githubTokenController;
  late final TextEditingController _companionNameController;
  bool _obscureGithubToken = true;
  bool _checkingUpdate = false;
  bool _downloading = false;
  double? _downloadProgress;
  bool _pushingEdits = false;

  @override
  void initState() {
    super.initState();
    _githubTokenController = TextEditingController(
      text: ref.read(githubTokenProvider) ?? '',
    );
    _companionNameController = TextEditingController(
      text: ref.read(companionNameProvider),
    );
  }

  @override
  void dispose() {
    _githubTokenController.dispose();
    _companionNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(appLanguageProvider);
    final mapTheme = ref.watch(mapThemeProvider);
    final palette = ref.watch(appPaletteProvider);
    final themeMode = ref.watch(themeModeProvider);
    final trembleEnabled = ref.watch(trembleEnabledProvider);
    final combatEffectsEnabled = ref.watch(combatEffectsEnabledProvider);
    final chestAutoOpen = ref.watch(chestAutoOpenProvider);
    final shipTurnTimer = ref.watch(shipTurnTimerProvider);
    final aimedShots = ref.watch(aimedShotsProvider);
    final alignmentHunters = ref.watch(alignmentHuntersEnabledProvider);
    final companionAutoTarget = ref.watch(companionAutoTargetProvider);
    final permadeathEnabled = ref.watch(permadeathEnabledProvider);
    final tutorial = ref.watch(tutorialProvider);
    final appMode = ref.watch(appModeProvider);
    final isEditMode = appMode == AppMode.edit;
    final autoReadAloud = ref.watch(autoReadAloudProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr(ref, 'settings'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _fold('settings_group_fights', [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'tremble_setting_title')),
                subtitle: _desc(tr(ref, 'tremble_setting_desc')),
                value: trembleEnabled,
                onChanged: (value) =>
                    ref.read(trembleEnabledProvider.notifier).setEnabled(value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'combat_effects_setting_title')),
                subtitle: _desc(tr(ref, 'combat_effects_setting_desc')),
                value: combatEffectsEnabled,
                onChanged: (value) => ref
                    .read(combatEffectsEnabledProvider.notifier)
                    .setEnabled(value),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'fight_speed_title')),
                subtitle: _desc(tr(ref, 'fight_speed_desc')),
              ),
              SegmentedButton<FightSpeed>(
                key: const Key('fight_speed_setting'),
                segments: [
                  for (final value in FightSpeed.values)
                    ButtonSegment(
                      value: value,
                      label: Text(
                        tr(ref, 'fight_speed_${value.name}'),
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                ],
                style: const ButtonStyle(
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 2),
                  ),
                ),
                selected: {ref.watch(fightSpeedProvider)},
                showSelectedIcon: false,
                onSelectionChanged: (picked) =>
                    setFightSpeed(ref, picked.first),
              ),
              const SizedBox(height: 8),
            ]),
            _fold('settings_group_tower', [
              // Every tutorial again, the Tower's and the story's, Vica's
              // lines with them (the newcomer review of 28 December): first
              // in the Tower's fold, and the same in the story's.
              _tutorialReplay(context, const Key('tutorial_replay_tower')),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'tower_motion_setting_title')),
                subtitle: _desc(tr(ref, 'tower_motion_setting_desc')),
              ),
              SegmentedButton<TowerMotionMode>(
                key: const Key('tower_motion_setting'),
                segments: [
                  for (final value in TowerMotionMode.values)
                    ButtonSegment(
                      value: value,
                      label: Text(tr(ref, 'tower_motion_${value.name}')),
                    ),
                ],
                selected: {ref.watch(towerMotionProvider)},
                showSelectedIcon: false,
                onSelectionChanged: (picked) =>
                    ref.read(towerMotionProvider.notifier).set(picked.first),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                key: const Key('tower_show_all_switch'),
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'tower_show_all_title')),
                subtitle: _desc(tr(ref, 'tower_show_all_desc')),
                value: ref.watch(
                  towerDiscoveryProvider.select((s) => s.showAll),
                ),
                onChanged: (value) =>
                    ref.read(towerDiscoveryProvider.notifier).setShowAll(value),
              ),

              SwitchListTile(
                key: const Key('tower_auto_roll_setting'),
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'tower_auto_roll_setting_title')),
                subtitle: _desc(tr(ref, 'tower_auto_roll_setting_desc')),
                value: ref.watch(towerAutoFirstRollProvider),
                onChanged: (value) => ref
                    .read(towerAutoFirstRollProvider.notifier)
                    .setEnabled(value),
              ),
              SwitchListTile(
                key: const Key('tower_foe_real_dice_setting'),
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'tower_foe_real_dice_setting_title')),
                subtitle: _desc(tr(ref, 'tower_foe_real_dice_setting_desc')),
                value: ref.watch(towerFoeRealDiceProvider),
                onChanged: (value) => ref
                    .read(towerFoeRealDiceProvider.notifier)
                    .setEnabled(value),
              ),
              SwitchListTile(
                key: const Key('armour_meter_setting'),
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'armour_meter_setting_title')),
                subtitle: _desc(tr(ref, 'armour_meter_setting_desc')),
                value: ref.watch(armourTryProvider),
                onChanged: (value) =>
                    ref.read(armourTryProvider.notifier).setEnabled(value),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'companion_auto_target_setting_title')),
                subtitle: _desc(tr(ref, 'companion_auto_target_setting_desc')),
                value: companionAutoTarget,
                onChanged: (value) => ref
                    .read(companionAutoTargetProvider.notifier)
                    .setEnabled(value),
              ),
            ]),
            _fold('language', [
              const SizedBox(height: 8),
              Text(
                tr(ref, 'language_coverage_note'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              SegmentedButton<AppLanguage>(
                segments: const [
                  ButtonSegment(
                    value: AppLanguage.en,
                    label: Text('English'),
                    icon: Text('🇬🇧'),
                  ),
                  ButtonSegment(
                    value: AppLanguage.fr,
                    label: Text('Français'),
                    icon: Text('🇫🇷'),
                  ),
                ],
                selected: {language},
                onSelectionChanged: (selection) {
                  ref
                      .read(appLanguageProvider.notifier)
                      .setLanguage(selection.first);
                },
              ),
            ]),
            _fold('theme_mode_section', [
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(tr(ref, 'theme_mode_system'), maxLines: 1),
                    ),
                    icon: const Icon(Icons.brightness_auto),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(tr(ref, 'theme_mode_light'), maxLines: 1),
                    ),
                    icon: const Icon(Icons.light_mode),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(tr(ref, 'theme_mode_dark'), maxLines: 1),
                    ),
                    icon: const Icon(Icons.dark_mode),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) {
                  ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(selection.first);
                },
              ),
              const SizedBox(height: 16),
              Text(
                tr(ref, 'palette_section_title'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              const SizedBox(height: 8),
              Text(
                tr(ref, 'palette_section_desc'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: AppPalette.values.map((p) {
                  final selected = palette == p;
                  final label = tr(ref, _paletteLabelKey(p));
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () =>
                        ref.read(appPaletteProvider.notifier).setPalette(p),
                    child: Container(
                      width: 96,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: p.swatch
                                .map(
                                  (color) => Container(
                                    width: 18,
                                    height: 18,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 6),
                          // Whole words at a big text size (v1.999): "crépusculaire"
                          // does not break inside itself.
                          WholeWordText(
                            text: label,
                            maxLines: 3,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          if (selected) ...[
                            const SizedBox(height: 2),
                            Icon(
                              Icons.check_circle,
                              size: IconSize.s16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ]),
            _fold('settings_group_story', [
              _tutorialReplay(context, const Key('tutorial_replay_story')),
              SwitchListTile(
                key: const Key('ship_turn_timer_setting'),
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'ship_turn_timer_setting_title')),
                subtitle: _desc(tr(ref, 'ship_turn_timer_setting_desc')),
                value: shipTurnTimer,
                onChanged: (value) =>
                    ref.read(shipTurnTimerProvider.notifier).setEnabled(value),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'aimed_shots_setting_title')),
                subtitle: _desc(tr(ref, 'aimed_shots_setting_desc')),
              ),
              SegmentedButton<AimedShots>(
                key: const Key('aimed_shots_setting'),
                segments: [
                  for (final value in AimedShots.values)
                    ButtonSegment(
                      value: value,
                      label: Text(tr(ref, 'aimed_shots_${value.name}')),
                    ),
                ],
                selected: {aimedShots},
                showSelectedIcon: false,
                onSelectionChanged: (picked) =>
                    ref.read(aimedShotsProvider.notifier).set(picked.first),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'permadeath_setting_title')),
                subtitle: _desc(tr(ref, 'permadeath_setting_desc')),
                value: permadeathEnabled,
                onChanged: (value) => ref
                    .read(permadeathEnabledProvider.notifier)
                    .setEnabled(value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'chest_auto_open_setting_title')),
                subtitle: _desc(tr(ref, 'chest_auto_open_setting_desc')),
                value: chestAutoOpen,
                onChanged: (value) =>
                    ref.read(chestAutoOpenProvider.notifier).setEnabled(value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'alignment_hunters_setting_title')),
                subtitle: _desc(tr(ref, 'alignment_hunters_setting_desc')),
                value: alignmentHunters,
                onChanged: (value) => ref
                    .read(alignmentHuntersEnabledProvider.notifier)
                    .setEnabled(value),
              ),
              const SizedBox(height: 12),
              Text(
                tr(ref, 'map_theme_section'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              const SizedBox(height: 8),
              Text(
                tr(ref, 'map_theme_description'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MapTheme?>(
                // `value` (not `initialValue`) is needed: mapTheme is a
                // watched provider value that can change from outside this
                // dropdown (e.g. a reset elsewhere).
                // ignore: deprecated_member_use
                value: mapTheme,
                // Expanded, with long labels cut short: a French label at a
                // big text size no longer pushes the field past the screen.
                isExpanded: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(
                      tr(ref, 'map_theme_auto_label'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...MapTheme.values.map(
                    (theme) => DropdownMenuItem(
                      value: theme,
                      child: Text(
                        tr(ref, mapThemeLabelKey(theme)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  ref.read(mapThemeProvider.notifier).setTheme(value);
                },
              ),
            ]),
            _fold('voice_section_title', [
              const SizedBox(height: 8),
              Text(
                tr(ref, 'voice_section_desc'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'auto_read_aloud_setting_title')),
                subtitle: _desc(tr(ref, 'auto_read_aloud_setting_desc')),
                value: autoReadAloud,
                onChanged: (value) =>
                    ref.read(autoReadAloudProvider.notifier).setEnabled(value),
              ),
              const ElevenLabsVoiceSettingsSection(),
            ]),
            _fold('interface_section_title', [
              const SizedBox(height: 8),
              SwitchListTile(
                key: const Key('politics_hints_setting'),
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'politics_hints_setting_title')),
                subtitle: _desc(tr(ref, 'politics_hints_setting_desc')),
                value: ref.watch(politicsHintsEnabledProvider),
                onChanged: (value) => ref
                    .read(politicsHintsEnabledProvider.notifier)
                    .setEnabled(value),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _companionNameController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: tr(ref, 'companion_name_label'),
                  hintText: tr(ref, 'companion_name_hint'),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.check),
                    tooltip: tr(ref, 'save'),
                    onPressed: () => ref
                        .read(companionNameProvider.notifier)
                        .setName(_companionNameController.text),
                  ),
                ),
                onSubmitted: (value) =>
                    ref.read(companionNameProvider.notifier).setName(value),
              ),
            ]),
            _fold('updates_section', [
              const SizedBox(height: 8),
              Text(
                '${tr(ref, 'current_version_label')}: ${AppInfo.version}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              // The app fetches its own update on Android (the APK) and on
              // iPhone (the IPA, handed to AltStore or SideStore); elsewhere
              // new versions come from the releases.
              if (updateFileExtension == null)
                Text(
                  tr(ref, 'updates_elsewhere_note'),
                  key: const Key('updates_elsewhere_note'),
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                OutlinedButton.icon(
                  onPressed: (_checkingUpdate || _downloading)
                      ? null
                      : _checkForUpdates,
                  icon: _checkingUpdate
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.system_update),
                  label: Text(
                    _checkingUpdate
                        ? tr(ref, 'checking_for_updates')
                        : tr(ref, 'check_for_updates_button'),
                  ),
                ),
              const SizedBox(height: 24),
              SwitchListTile(
                key: const Key('feedback_setting'),
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'feedback_setting_title')),
                subtitle: _desc(tr(ref, 'feedback_setting_desc')),
                value: ref.watch(feedbackEnabledProvider),
                onChanged: (value) => ref
                    .read(feedbackEnabledProvider.notifier)
                    .setEnabled(value),
              ),
              const SlowFramesSettings(),
            ]),
            _fold('app_mode_section_title', [
              const SizedBox(height: 8),
              Text(
                tr(ref, 'app_mode_section_desc'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              SegmentedButton<AppMode>(
                segments: [
                  ButtonSegment(
                    value: AppMode.edit,
                    label: Text(tr(ref, 'edit_mode_label')),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  ButtonSegment(
                    value: AppMode.inGame,
                    label: Text(tr(ref, 'in_game_mode_label')),
                    icon: const Icon(Icons.sports_esports_outlined),
                  ),
                ],
                selected: {appMode},
                onSelectionChanged: (selection) {
                  ref.read(appModeProvider.notifier).setMode(selection.first);
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(ref, 'tutorial_setting_title')),
                subtitle: _desc(tr(ref, 'tutorial_setting_desc')),
                value: tutorial.enabled,
                onChanged: (value) =>
                    ref.read(tutorialProvider.notifier).setEnabled(value),
              ),
              ListTile(
                key: const Key('intro_replay'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.movie_outlined),
                title: Text(tr(ref, 'intro_replay_title')),
                subtitle: _desc(tr(ref, 'intro_replay_desc')),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<bool>(builder: (_) => const IntroScreen()),
                ),
              ),
            ]),
            if (isEditMode)
              _fold('dev_tools_section', [
                const SizedBox(height: 24),
                Text(
                  tr(ref, 'github_sync_title'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  tr(ref, 'github_sync_desc'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _githubTokenController,
                  obscureText: _obscureGithubToken,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: tr(ref, 'github_token_label'),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureGithubToken
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      tooltip: _obscureGithubToken
                          ? tr(ref, 'show_token_tooltip')
                          : tr(ref, 'hide_token_tooltip'),
                      onPressed: () => setState(
                        () => _obscureGithubToken = !_obscureGithubToken,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final token = _githubTokenController.text.trim();
                          if (token.isEmpty) return;
                          await ref
                              .read(githubTokenProvider.notifier)
                              .setToken(token);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(tr(ref, 'github_token_saved')),
                            ),
                          );
                        },
                        child: Text(tr(ref, 'save')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () async {
                        _githubTokenController.clear();
                        await ref
                            .read(githubTokenProvider.notifier)
                            .clearToken();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(tr(ref, 'github_token_removed')),
                          ),
                        );
                      },
                      child: Text(tr(ref, 'clear_button')),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  tr(ref, 'dev_tools_section'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PlaythroughSimulatorScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_circle_outline),
                  label: Text(tr(ref, 'auto_playthrough_button')),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pushingEdits ? null : _pushEditsToGithub,
                  icon: _pushingEdits
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload),
                  label: Text(tr(ref, 'push_edits_button')),
                ),
              ]),
            const SizedBox(height: 32),
            Center(
              child: Text(
                AppInfo.displayName,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Which row is open (one at a time).
  String? _open;

  /// "Replay all tutorials": the story's and the Tower's (its practice
  /// offered, Vica's lines, the rings and the how-to lines).
  Widget _tutorialReplay(BuildContext context, Key key) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          key: key,
          onPressed: () async {
            await ref.read(tutorialProvider.notifier).reset();
            // The Tower's too: its practice offered, Vica's lines,
            // the rings and the how-to lines.
            await forgetPracticeOffers();
            for (final hint in [aimHintSeenProvider, hurryHintSeenProvider]) {
              await ref.read(hint.notifier).setEnabled(false);
            }
            await ref
                .read(towerDiscoveryProvider.notifier)
                .replayLessons(const {
              towerCardTakenId,
              towerFireBagSeen,
              towerFireSkySeen,
              'setback',
            });
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(tr(ref, 'tutorial_reset_notice'))),
            );
          },
          icon: const Icon(Icons.replay),
          label: Text(tr(ref, 'tutorial_replay_button')),
        ),
      );

  /// A section of the page: one row; a tap opens its settings and closes the
  /// one that was open; the open row wears a thin frame, so where it ends is
  /// plain.
  Widget _fold(String titleKey, List<Widget> children) {
    final theme = Theme.of(context);
    final open = _open == titleKey;
    final summary = switch (titleKey) {
      'language' => Text(
          ref.watch(appLanguageProvider) == AppLanguage.fr
              ? 'Fran\u00e7ais'
              : 'English',
        ),
      'theme_mode_section' => Text(
          tr(ref, 'theme_mode_${ref.watch(themeModeProvider).name}'),
        ),
      'app_mode_section_title' => Text(
          tr(
            ref,
            ref.watch(appModeProvider) == AppMode.edit
                ? 'edit_mode_label'
                : 'in_game_mode_label',
          ),
        ),
      'updates_section' => const Text(AppInfo.version),
      _ => null,
    };
    return Container(
      key: Key('settings_fold_$titleKey'),
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: open ? theme.colorScheme.outline : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: Key('settings_fold_head_$titleKey'),
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _open = open ? null : titleKey),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(ref, titleKey),
                          style: theme.textTheme.titleMedium,
                        ),
                        if (summary != null) summary,
                      ],
                    ),
                  ),
                  Icon(open ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
        ],
      ),
    );
  }

  /// A setting's description: its first two lines, and a visible sign
  /// (the (i)) that opens the whole text when there is more.
  Widget _desc(String text) {
    final short = _shortOf(text);
    final more = short != text;
    final line = Text(short);
    if (!more) return line;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(c).pop(),
              child: Text(tr(ref, 'close_button')),
            ),
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(child: line),
          const SizedBox(width: 6),
          const Icon(Icons.info_outline, size: IconSize.s16),
        ],
      ),
    );
  }

  /// One short whole sentence of [text] (its first; cut at its first comma or
  /// colon when that one is long), never ended by "...": the rest is under
  /// the (i).
  static String _shortOf(String text) {
    final first = text.split(RegExp(r'(?<=[.!?])\s')).first;
    if (first.length <= 80) return first;
    final cut = RegExp(r'[,:;]| \(').firstMatch(first.substring(20));
    if (cut == null) return first;
    return '${first.substring(0, 20 + cut.start)}.';
  }

  Future<void> _pushEditsToGithub() async {
    final lang = ref.read(appLanguageProvider);
    final token = ref.read(githubTokenProvider);
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trFor(lang, 'set_github_token_first_message'))),
      );
      return;
    }

    final changes = await collectLocalDataEdits();
    if (!mounted) return;
    if (changes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trFor(lang, 'no_local_edits_message'))),
      );
      return;
    }

    final defaultBranch = 'app-edits-${DateTime.now().millisecondsSinceEpoch}';
    final branchController = TextEditingController(text: defaultBranch);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(trFor(lang, 'push_confirm_title')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(trFor(lang, 'push_confirm_message')),
              const SizedBox(height: 8),
              ...changes.map((c) => Text('• ${c.path}')),
              const SizedBox(height: 16),
              TextField(
                controller: branchController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: trFor(lang, 'branch_name_label'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(trFor(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(trFor(lang, 'push_button')),
          ),
        ],
      ),
    );
    final branchName = branchController.text.trim().isEmpty
        ? defaultBranch
        : branchController.text.trim();
    branchController.dispose();
    if (confirmed != true) return;

    setState(() => _pushingEdits = true);
    try {
      final result = await pushEditsToGitHub(
        token: token,
        branchName: branchName,
        changes: changes,
      );
      if (!mounted) return;
      setState(() => _pushingEdits = false);
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(trFor(lang, 'push_success_title')),
          content: SelectableText(
            '${trFor(lang, 'push_success_message')}\n\n${result.compareUrl}',
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: result.compareUrl));
                if (!dialogContext.mounted) return;
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(content: Text(trFor(lang, 'link_copied_message'))),
                );
              },
              child: Text(trFor(lang, 'copy_link_button')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(trFor(lang, 'close_button')),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _pushingEdits = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${trFor(lang, 'push_failed_prefix')}: $e')),
      );
    }
  }

  String _paletteLabelKey(AppPalette palette) {
    switch (palette) {
      case AppPalette.stitchedInk:
        return 'palette_stitched_ink';
      case AppPalette.deepPurple:
        return 'palette_deep_purple';
      case AppPalette.weatheredEarth:
        return 'palette_weathered_earth';
      case AppPalette.autumnMeadow:
        return 'palette_autumn_meadow';
      case AppPalette.duskHorizon:
        return 'palette_dusk_horizon';
      case AppPalette.auroraDusk:
        return 'palette_aurora_dusk';
      case AppPalette.roseNoir:
        return 'palette_rose_noir';
      case AppPalette.mistSlate:
        return 'palette_mist_slate';
    }
  }

  Future<void> _checkForUpdates() async {
    final lang = ref.read(appLanguageProvider);
    final githubToken = ref.read(githubTokenProvider);

    // This repo is private, so an unauthenticated check always fails with
    // a 404 that otherwise just looks like a generic network error. Catch
    // that upfront with a message that actually explains what to do,
    // rather than spending a round trip to fail the same way every time.
    if (githubToken == null || githubToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trFor(lang, 'update_check_needs_token'))),
      );
      return;
    }

    setState(() => _checkingUpdate = true);
    UpdateInfo? info;
    var failed = false;
    try {
      info = await checkForUpdate(
        githubToken: githubToken,
        fileExtension: updateFileExtension!,
      );
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() => _checkingUpdate = false);

    if (failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trFor(lang, 'update_check_failed'))),
      );
      return;
    }
    if (info == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trFor(lang, 'up_to_date_message'))),
      );
      return;
    }

    // An iPhone can't install the IPA by itself: the app downloads it and
    // hands it over (see installUpdate), and says so first.
    final iphone = updateFileExtension == '.ipa';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(trFor(lang, 'update_available_title')),
        content: Text(
          '${trFor(lang, 'update_available_prefix')} ${info!.version} '
          '${trFor(lang, iphone ? 'update_available_suffix_ios' : 'update_available_suffix')}'
          '${iphone ? '\n\n${trFor(lang, 'ios_update_hint')}' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(trFor(lang, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              trFor(
                lang,
                iphone ? 'download_open_button' : 'download_install_button',
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await _downloadAndInstall(info);
    }
  }

  Future<void> _downloadAndInstall(UpdateInfo info) async {
    final lang = ref.read(appLanguageProvider);
    final githubToken = ref.read(githubTokenProvider);
    setState(() {
      _downloading = true;
      _downloadProgress = null;
    });

    if (!mounted) return;
    StateSetter? dialogSetState;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) {
            dialogSetState = setDialogState;
            return AlertDialog(
              title: Text(trFor(lang, 'downloading_label')),
              content: LinearProgressIndicator(value: _downloadProgress),
            );
          },
        ),
      ),
    );

    try {
      final path = await downloadUpdate(
        info,
        githubToken: githubToken,
        onProgress: (p) {
          _downloadProgress = p;
          dialogSetState?.call(() {});
        },
      );
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      final installResult = await installUpdate(path);
      if (!installResult.launched) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              trFor(
                lang,
                updateFileExtension == '.ipa'
                    ? 'ios_open_failed'
                    : 'install_failed',
              ),
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(trFor(lang, 'download_failed'))));
    } finally {
      if (mounted) {
        setState(() {
          _downloading = false;
          _downloadProgress = null;
        });
      }
    }
  }
}
