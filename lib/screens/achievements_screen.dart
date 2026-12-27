import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/help_hint.dart';

import '../gamedata/db_schema.dart';
import '../l10n/app_strings.dart';
import '../providers/app_mode_provider.dart';
import '../providers/game_db_providers.dart';
import '../providers/player_session_provider.dart';
import '../tutorial/guide_tour.dart';
import '../tutorial/tutorial_topics.dart';
import '../widgets/moments.dart';
import '../theme/palette.dart';
import '../widgets/ink_loading.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievementsAsync = ref.watch(
      localizedDbProvider(achievementsSchema),
    );
    final session = ref.watch(playerSessionProvider);
    // In play, an achievement keeps its name and how to earn it hidden
    // until it is earned.
    final reveal = ref.watch(appModeProvider) == AppMode.edit;

    return TutorialTrigger(
      topic: TutorialTopic.achievements,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr(ref, 'achievements_title')),
          actions: const [TourInfoButton(topic: TutorialTopic.achievements)],
        ),
        body: achievementsAsync.when(
          data: (records) {
            final keys = records.keys.toList()..sort();
            final unlockedCount = keys
                .where(session.unlockedAchievementIds.contains)
                .length;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '${tr(ref, 'achievements_progress_label')}: $unlockedCount / ${keys.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ...keys.map((id) {
                  final record = records[id] as Map<String, dynamic>;
                  final unlocked = session.unlockedAchievementIds.contains(id);
                  final shown = unlocked || reveal;
                  final name = shown
                      ? record['achievementName']?.toString() ?? id
                      : tr(ref, 'achievement_hidden_name');
                  final description = shown
                      ? record['description']?.toString() ?? ''
                      : tr(ref, 'achievement_hidden_desc');
                  final colorScheme = Theme.of(context).colorScheme;
                  return Card(
                    color: unlocked ? colorScheme.primaryContainer : null,
                    child: ListTile(
                      leading: unlocked
                          ? BadgeRing(
                              colour: colorScheme.primary,
                              child: Icon(
                                Icons.emoji_events,
                                color: colorScheme.primary,
                              ),
                            )
                          : Icon(
                              Icons.emoji_events_outlined,
                              color: colorScheme.outline,
                            ),
                      title: Text(
                        name,
                        style: unlocked
                            ? null
                            : TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                      subtitle: Text(description),
                      trailing: unlocked
                          ? const Icon(Icons.check_circle, color: Palette.good)
                          : null,
                    ),
                  );
                }),
              ],
            );
          },
          loading: () => const InkLoading(),
          error: (error, stack) => Center(
            child: Text('${tr(ref, 'failed_to_load_achievements')}: $error'),
          ),
        ),
      ),
    );
  }
}
