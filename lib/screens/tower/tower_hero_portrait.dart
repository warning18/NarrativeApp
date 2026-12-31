// The hero's portrait (2.10.555, the user's one panel): on a page where the
// hero does not stand (a fight's landing, the table, a door), the four tab
// banners are gone and this small portrait in the top right corner opens the
// hero's panel at a tap. By the fire the hero himself opens it (a double tap,
// a long press, or a screen reader's tap).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_strings.dart';
import '../../widgets/hero_doll.dart';
import '../../widgets/native_figure.dart';
import 'tower_providers.dart' show towerProvider;
import 'ink/ink_palette.dart';

/// The portrait's side.
const double towerHeroPortraitSide = 52;

class TowerHeroPortrait extends ConsumerWidget {
  const TowerHeroPortrait({
    super.key,
    required this.raceId,
    required this.professionId,
    required this.onOpen,
  });

  final String raceId, professionId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final files = ref.watch(heroDollFilesProvider).value ?? const <String>{};
    final asset = heroDollFigureOf(raceId, professionId, 0, files: files).asset;
    final native = nativeHeroFigureOf(raceId, professionId,
        peoples: ref.watch(towerProvider).value?.run?.peopleSkills ?? false);
    return Semantics(
      button: true,
      label: tr(ref, 'tower_hero_open'),
      excludeSemantics: true,
      onTap: onOpen,
      child: GestureDetector(
        key: const Key('tower_hero_portrait'),
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: Container(
          width: towerHeroPortraitSide,
          height: towerHeroPortraitSide,
          decoration: BoxDecoration(
              color: inkDark,
              shape: BoxShape.circle,
              border: Border.all(color: inkGold, width: 2)),
          child: ClipOval(
            child: asset == null
                ? const Icon(Icons.person, color: inkPaper)
                // The face: the figure twice its size, its head in the ring.
                : OverflowBox(
                    maxWidth: towerHeroPortraitSide * 1.6,
                    maxHeight: towerHeroPortraitSide * 1.6,
                    alignment: const Alignment(0, -0.2),
                    child: native != null
                        ? NativeHeroPicture(
                            figure: native,
                            direction: 'south',
                            side: towerHeroPortraitSide * 1.6,
                            roomAbove: false,
                            byHead: true)
                        : Image.asset(asset,
                            width: towerHeroPortraitSide * 1.6,
                            height: towerHeroPortraitSide * 1.6,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.none,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.person, color: inkPaper)),
                  ),
          ),
        ),
      ),
    );
  }
}
