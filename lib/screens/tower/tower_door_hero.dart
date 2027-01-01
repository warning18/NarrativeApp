// The hero by the Tower's door (2.10.555, the user's start order): the hero who
// climbs next stands at the left of the door, their people and calling over
// them, with "Change hero" under the words. A first visit opens the
// character page before the Tower; a returning player finds their last hero
// here; a climb under way shows its own hero (no change: a new climb picks
// on the character page, as before).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_calling_name.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../widgets/hero_doll.dart';
import '../../widgets/native_figure.dart';
import 'tower_providers.dart' show towerProvider;
import 'ink/ink_palette.dart';

/// The column's width, at the door's left.
const double towerDoorHeroWidth = 92;

/// The figure's height.
const double towerDoorHeroFigure = 96;

/// The hero by the door: [raceId] and [professionId]; [onChange] (null: no
/// change, a climb under way) opens the character page.
class TowerDoorHero extends ConsumerWidget {
  const TowerDoorHero({
    super.key,
    required this.raceId,
    required this.professionId,
    this.onChange,
  });

  final String raceId, professionId;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final races = ref.watch(localizedDbProvider(racesSchema)).value ?? const {};
    final callings =
        ref.watch(localizedDbProvider(professionsSchema)).value ?? const {};
    final race = (races[raceId] as Map?)?.cast<String, dynamic>();
    final people = '${race?['raceName'] ?? raceId}';
    final calling =
        towerCallingNameIn(callings.cast<String, dynamic>(), professionId);
    final files = ref.watch(heroDollFilesProvider).value ?? const <String>{};
    final figure = heroDollFigureOf(raceId, professionId, 0, files: files);
    final native = nativeHeroFigureOf(raceId, professionId,
        peoples: ref.watch(towerProvider).value?.run?.peopleSkills ?? false);
    return SizedBox(
      key: const Key('tower_door_hero'),
      width: towerDoorHeroWidth,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        DecoratedBox(
          decoration: BoxDecoration(
              color: inkBlack.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(2)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Text('$people\n$calling',
                key: const Key('tower_door_hero_name'),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: inkPaper, height: 1.2)),
          ),
        ),
        if (onChange != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Semantics(
              button: true,
              child: GestureDetector(
                key: const Key('tower_change_hero'),
                behavior: HitTestBehavior.opaque,
                onTap: onChange,
                child: Container(
                  // Two lines in the door's left margin, clear of the
                  // windows (the manager's note).
                  constraints:
                      const BoxConstraints(minHeight: 44, minWidth: 84),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                      color: inkBlack.withValues(alpha: 0.7),
                      border: Border.all(color: inkPaper, width: 2)),
                  // Two lines, cut at the first space ("Change / hero",
                  // « Changer / de héros »), the word never broken.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                        tr(ref, 'tower_change_hero').replaceFirst(' ', '\n'),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: theme.textTheme.labelLarge
                            ?.copyWith(color: inkPaper, height: 1.1)),
                  ),
                ),
              ),
            ),
          ),
        if (native case final native? when figure.asset != null)
          NativeHeroPicture(
              figure: native, direction: 'south', side: towerDoorHeroFigure)
        else if (figure.asset case final asset?)
          Image.asset(asset,
              height: towerDoorHeroFigure,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
              errorBuilder: (_, __, ___) =>
                  const SizedBox(height: towerDoorHeroFigure)),
      ]),
    );
  }
}
