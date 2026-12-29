// The Tower's leaning button (InkButton), moved here from the Tower's ink
// kit so other screens can use it as it is (the Descent's "Go down", the
// consistency work of 24 December 2026). Look unchanged; ink_kit.dart
// re-exports it.
import 'weather_holes.dart' show NoWeather;

import 'package:flutter/material.dart';

import '../screens/tower/ink/ink_palette.dart';
import '../screens/tower/ink/ink_seed.dart';
import '../screens/tower/ink/ink_weather.dart';
import '../screens/tower/ink/ink_worn.dart';
import '../theme/stitched_ink.dart';
import 'fit_words_text.dart';

/// How far the brush lettering and the buttons lean.
const double inkSkew = 0.2;

/// The Tower's button: a [FilledButton] (so it behaves as one) leaning like
/// the brush lettering. The one that goes on is [primary] (red); the others
/// are black with a paper line, or ink on a paper panel ([onPaper]); [paper]
/// is a sheet of paper in a thick ink stroke, its word in ink (the Tower's
/// Enter Battle, v2.10.391).
class InkButton extends StatelessWidget {
  const InkButton({
    super.key,
    this.buttonKey,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.onPaper = false,
    this.paper = false,
    this.height = 40,
    this.minWidth = 0,
    this.intrinsicSafe = false,
    this.maxLines = 2,
    this.subLabel,
  });

  /// The word's lines at most: it shrinks to fit them (a short phone's row
  /// of two keeps each word on one line).
  final int maxLines;

  /// A small second line under the label (what the choice costs), in the
  /// button's own colour, a size down.
  final String? subLabel;

  /// True where the button sits in an intrinsic-size box (a dialog's actions).
  final bool intrinsicSafe;

  /// The key of the [FilledButton] itself, which the screens and tests read
  /// as one (the wrapper carries none).
  final Key? buttonKey;
  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final bool onPaper;
  final bool paper;
  final double height;

  /// The button's least width (0: as wide as its word).
  final double minWidth;

  @override
  Widget build(BuildContext context) => NoWeather(child: _build(context));

  Widget _build(BuildContext context) {
    final seed = inkSeedOf(buttonKey ?? key, label);
    final red = seed.red;
    final fill = paper
        ? inkPaper
        : primary
            ? red
            : (onPaper ? inkOnPaper : inkBlack);
    final line = paper
        ? inkOnPaper
        : primary
            ? red
            : (onPaper ? inkOnPaper : seed.paper);
    // The piece is as wide as the button (left, as the button always sat), not
    // the row it is in: the snow rests on the button, never on a rule of the
    // screen's width.
    return Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: InkWeatherPiece(
        seed: seed,
        child: InkWorn(
          // No stains on the paper one: they read as dirt on it.
          seed: seed,
          marks: !paper,
          child: _button(fill, line),
        ),
      ),
    );
  }

  Widget _button(Color fill, Color line) {
    return Transform(
      transform: Matrix4.skewX(-inkSkew),
      child: FilledButton(
        key: buttonKey,
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(minWidth, height),
          // Side padding that leaves a long word its room in a half row.
          padding: const EdgeInsets.symmetric(horizontal: 12),
          backgroundColor: fill,
          disabledBackgroundColor: inkDark,
          foregroundColor: paper ? inkOnPaper : inkPaper,
          disabledForegroundColor: inkGrey,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: onPressed == null ? inkSlate : line,
              width: paper ? 3 : 1.5,
            ),
          ),
          textStyle: TextStyle(
            fontFamily: InkFonts.display,
            fontSize: paper ? 18 : 14,
            height: 1.05,
          ),
        ),
        child: Transform(
          transform: Matrix4.skewX(inkSkew),
          child: subLabel == null
              ? FitWordsText(
                  label,
                  maxLines: maxLines,
                  textAlign: TextAlign.center,
                  intrinsicSafe: intrinsicSafe,
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FitWordsText(
                        label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        intrinsicSafe: intrinsicSafe,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subLabel!,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: const TextStyle(
                          fontFamily: InkFonts.prose,
                          fontSize: 11,
                          height: 1.15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
