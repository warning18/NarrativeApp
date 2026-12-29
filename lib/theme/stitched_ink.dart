import 'frame_style.dart';
import '../widgets/tap_notice.dart' show tipStay;

import 'package:flutter/material.dart';

import 'palette.dart';
import 'pixel_chip.dart';

/// "Stitched Ink", the app's look: a dark book you read, stitched to a
/// game you play.
///
/// - The prose is the hero: story text is Spectral at reading size, and
///   the chrome around it steps back.
/// - Systems speak in pixels: numbers, labels, buttons and dice use
///   Pixelify Sans, so mechanics read as game and writing reads as book.
/// - Titles, chapters and places are set in IM Fell English SC.
/// - 4 px corners and 1 px seams instead of shadows.
///
/// [buildAppTheme] applies the type and shapes to any [ColorScheme], so
/// every palette in Settings shares them; [stitchedInkScheme] is the
/// palette the look was drawn in (Shroud ground, Banner gold, Void purple),
/// with a parchment variant for light mode.
class InkFonts {
  InkFonts._();

  /// Narration and body text.
  static const String prose = 'Spectral';

  /// Numbers, labels, buttons, dice.
  static const String system = 'PixelifySans';

  /// Chapters, places, screen titles.
  static const String display = 'IMFellEnglishSC';
}

/// Body text in the ink look: [InkFonts.prose] at [size] in [color]; the line
/// [height] and the [weight] as the screen needs (the Tower's pages, which each
/// declared their own copy before v2.10.398).
TextStyle inkProse(
  double size,
  Color color, {
  double? height = 1.2,
  FontWeight? weight,
}) =>
    TextStyle(
      fontFamily: InkFonts.prose,
      fontSize: size,
      height: height,
      color: color,
      fontWeight: weight,
    );

/// A title in the ink look: [InkFonts.display] at [size] in [color].
TextStyle inkDisplay(double size, Color color, {double? height = 1.1}) =>
    TextStyle(
      fontFamily: InkFonts.display,
      fontSize: size,
      height: height,
      color: color,
    );

/// Colours with a meaning beyond the [ColorScheme]: HP, attacks, mana,
/// the Void, healing, and the page's seams. Read with
/// `Theme.of(context).extension<InkColors>()` or [InkColors.of].
@immutable
class InkColors extends ThemeExtension<InkColors> {
  const InkColors({
    required this.gold,
    required this.blood,
    required this.ember,
    required this.tide,
    required this.voidColor,
    required this.heal,
    required this.seam,
    required this.ash,
  });

  /// The main action; where the player is.
  final Color gold;

  /// HP and damage taken.
  final Color blood;

  /// Attacks, danger, telegraphs.
  final Color ember;

  /// Mana, the sea, defending.
  final Color tide;

  /// The tear, Rare items, alignment.
  final Color voidColor;

  /// Healing.
  final Color heal;

  /// Borders and dividers: the page's stitching.
  final Color seam;

  /// Quiet, secondary text.
  final Color ash;

  static const InkColors dark = InkColors(
    gold: Palette.goldDark,
    blood: Palette.bloodDark,
    ember: Palette.emberDark,
    tide: Palette.tideDark,
    voidColor: Palette.voidDark,
    heal: Palette.healDark,
    seam: Palette.seamDark,
    ash: Palette.ashDark,
  );

  static const InkColors light = InkColors(
    gold: Palette.goldLight,
    blood: Palette.bloodLight,
    ember: Palette.emberLight,
    tide: Palette.tideLight,
    voidColor: Palette.voidLight,
    heal: Palette.healLight,
    seam: Palette.seamLight,
    ash: Palette.ashLight,
  );

  /// The theme's own, or the dark or light default when a theme was built
  /// without one (a test's bare MaterialApp).
  static InkColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<InkColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  InkColors copyWith({
    Color? gold,
    Color? blood,
    Color? ember,
    Color? tide,
    Color? voidColor,
    Color? heal,
    Color? seam,
    Color? ash,
  }) =>
      InkColors(
        gold: gold ?? this.gold,
        blood: blood ?? this.blood,
        ember: ember ?? this.ember,
        tide: tide ?? this.tide,
        voidColor: voidColor ?? this.voidColor,
        heal: heal ?? this.heal,
        seam: seam ?? this.seam,
        ash: ash ?? this.ash,
      );

  @override
  InkColors lerp(ThemeExtension<InkColors>? other, double t) {
    if (other is! InkColors) return this;
    return InkColors(
      gold: Color.lerp(gold, other.gold, t)!,
      blood: Color.lerp(blood, other.blood, t)!,
      ember: Color.lerp(ember, other.ember, t)!,
      tide: Color.lerp(tide, other.tide, t)!,
      voidColor: Color.lerp(voidColor, other.voidColor, t)!,
      heal: Color.lerp(heal, other.heal, t)!,
      seam: Color.lerp(seam, other.seam, t)!,
      ash: Color.lerp(ash, other.ash, t)!,
    );
  }
}

/// The Stitched Ink palette: Shroud and Cloth with Bone ink and Banner
/// gold in the dark; parchment and sepia ink in the light.
ColorScheme stitchedInkScheme(Brightness brightness) {
  if (brightness == Brightness.dark) {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Palette.goldDark,
      onPrimary: Palette.amber7,
      primaryContainer: Color(0xFF2E2A1A),
      onPrimaryContainer: Palette.goldDark,
      secondary: Palette.tideDark,
      onSecondary: Color(0xFF0E1A1A),
      secondaryContainer: Color(0xFF14262A),
      onSecondaryContainer: Color(0xFF7FD0D0),
      tertiary: Palette.voidDark,
      onTertiary: Color(0xFF1A1225),
      tertiaryContainer: Palette.night17,
      onTertiaryContainer: Color(0xFFC4B2EE),
      error: Palette.bloodDark,
      onError: Color(0xFF1A0908),
      errorContainer: Color(0xFF2E1A1A),
      onErrorContainer: Color(0xFFE88A84),
      surface: Palette.night8,
      onSurface: Palette.paper89,
      onSurfaceVariant: Palette.ashDark,
      surfaceContainerLowest: Color(0xFF0E0D10),
      surfaceContainerLow: Palette.night11,
      surfaceContainer: Color(0xFF1F1C23),
      surfaceContainerHigh: Palette.night15a,
      surfaceContainerHighest: Color(0xFF29252E),
      surfaceTint: Colors.transparent,
      outline: Palette.stone36,
      outlineVariant: Palette.seamDark,
      inverseSurface: Palette.paper89,
      onInverseSurface: Palette.night8,
      inversePrimary: Palette.goldLight,
      shadow: Colors.black,
      scrim: Colors.black,
    );
  }
  return const ColorScheme(
    brightness: Brightness.light,
    primary: Palette.goldLight,
    onPrimary: Palette.white,
    primaryContainer: Color(0xFFF2DFB0),
    onPrimaryContainer: Color(0xFF3A2600),
    secondary: Color(0xFF226565),
    onSecondary: Palette.white,
    secondaryContainer: Color(0xFFCFE6E3),
    onSecondaryContainer: Color(0xFF0E3333),
    tertiary: Palette.voidLight,
    onTertiary: Palette.white,
    tertiaryContainer: Color(0xFFE4DAF6),
    onTertiaryContainer: Color(0xFF2A1A55),
    error: Color(0xFFA5302A),
    onError: Palette.white,
    errorContainer: Color(0xFFF5D9D5),
    onErrorContainer: Color(0xFF4A0E0A),
    surface: Color(0xFFF3EBD8),
    onSurface: Color(0xFF231F1A),
    onSurfaceVariant: Color(0xFF5E574B),
    surfaceContainerLowest: Color(0xFFFBF6EA),
    surfaceContainerLow: Color(0xFFEFE6D1),
    surfaceContainer: Color(0xFFEAE0C9),
    surfaceContainerHigh: Color(0xFFE4D9C0),
    surfaceContainerHighest: Color(0xFFDDD1B6),
    surfaceTint: Colors.transparent,
    outline: Color(0xFF9C917C),
    outlineVariant: Color(0xFFCFC4AE),
    inverseSurface: Color(0xFF231F1A),
    onInverseSurface: Color(0xFFF3EBD8),
    inversePrimary: Palette.goldDark,
    shadow: Colors.black,
    scrim: Colors.black,
  );
}

/// One transition on every platform: the app moves the same way everywhere.
final PageTransitionsTheme _inkTransitions = PageTransitionsTheme(
  builders: {
    for (final p in TargetPlatform.values) p: const InkPageTransitions(),
  },
);

/// The app's theme over [scheme]: Stitched Ink's type, shapes and
/// components, in whatever colours the palette gives.
ThemeData buildAppTheme(ColorScheme scheme, {FrameStyle? frames}) {
  final dark = scheme.brightness == Brightness.dark;
  final ink = dark ? InkColors.dark : InkColors.light;
  // Seams and quiet text follow the scheme, so other palettes keep their
  // own tint; the meaning colours stay the same everywhere.
  final colors = ink.copyWith(
    seam: scheme.outlineVariant,
    ash: scheme.onSurfaceVariant,
  );
  const radius = BorderRadius.all(Radius.circular(4));
  const shape = RoundedRectangleBorder(borderRadius: radius);
  final seamSide = BorderSide(color: scheme.outlineVariant);

  final base = ThemeData(
    colorScheme: scheme,
    brightness: scheme.brightness,
    useMaterial3: true,
    fontFamily: InkFonts.prose,
  );
  final t = base.textTheme;
  TextStyle? display(TextStyle? s) =>
      s?.copyWith(fontFamily: InkFonts.display, fontWeight: FontWeight.w400);
  TextStyle? system(TextStyle? s) => s?.copyWith(fontFamily: InkFonts.system);
  final textTheme = t.copyWith(
    displayLarge: display(t.displayLarge),
    displayMedium: display(t.displayMedium),
    displaySmall: display(t.displaySmall),
    headlineLarge: display(t.headlineLarge),
    headlineMedium: display(t.headlineMedium),
    headlineSmall: display(t.headlineSmall),
    titleLarge: display(t.titleLarge),
    titleMedium: system(t.titleMedium),
    titleSmall: system(t.titleSmall),
    labelLarge: system(t.labelLarge),
    labelMedium: system(t.labelMedium),
    labelSmall: system(t.labelSmall),
    bodyLarge: t.bodyLarge?.copyWith(height: 1.5),
  );
  const buttonText = TextStyle(
    fontFamily: InkFonts.system,
    fontSize: 15,
    height: 1.2,
  );
  const buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 10);

  final framed = frames;
  final parchment = scheme.brightness == Brightness.light;
  ButtonStyle frameButton(bool primary) => ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStatePropertyAll(
          primary ? const Color(0xFFF4E8CF) : const Color(0xFFE8DCC0),
        ),
        shape: WidgetStateProperty.resolveWith((states) {
          final off = states.contains(WidgetState.disabled);
          final down = states.contains(WidgetState.pressed);
          // Only the wood tier keeps the honey primary face: the bronze,
          // sapphire and gold ones read as one flat colour, so iron, silver
          // and gilt wear the kit's steel face.
          final honey = primary && framed!.material == FrameMaterial.wood;
          return FrameBorder(
            piece: honey
                ? (off
                    ? FramePiece.buttonPrimaryDisabled
                    : down
                        ? FramePiece.buttonPrimaryPressed
                        : FramePiece.buttonPrimary)
                : (off
                    ? FramePiece.buttonSecondaryDisabled
                    : down
                        ? FramePiece.buttonSecondaryPressed
                        : FramePiece.buttonSecondary),
            material: framed!.material,
            env: EnvDecor.none,
            pixel: framed.compactScale,
            fillCenter: true,
            plate: switch (framed.material) {
              FrameMaterial.wood =>
                off ? Palette.brown13 : const Color(0xFF3B2814),
              // The silver face has an engraved line across its middle,
              // which would run through the label.
              FrameMaterial.silver =>
                off ? const Color(0xFF3A3F47) : const Color(0xFF3E4856),
              _ => null,
            },
          );
        }),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      );
  return base.copyWith(
    pageTransitionsTheme: _inkTransitions,
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    extensions: [colors, if (framed != null) framed],
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shape: Border(bottom: seamSide),
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      actionsIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      titleTextStyle: TextStyle(
        fontFamily: InkFonts.display,
        fontSize: 22,
        color: scheme.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: shape,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: InkFonts.system,
          fontSize: 12,
          color: states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: framed != null
          ? frameButton(true).merge(
              FilledButton.styleFrom(
                textStyle: buttonText.copyWith(fontWeight: FontWeight.w600),
              ),
            )
          : FilledButton.styleFrom(
              shape: shape,
              padding: buttonPadding,
              textStyle: buttonText.copyWith(fontWeight: FontWeight.w600),
            ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shape: shape,
        backgroundColor: scheme.surfaceContainerHighest,
        foregroundColor: scheme.onSurface,
        padding: buttonPadding,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: shape,
        padding: buttonPadding,
        side: BorderSide(color: scheme.outline),
        foregroundColor: scheme.onSurface,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: shape, textStyle: buttonText),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: shape,
        textStyle: buttonText.copyWith(fontSize: 13),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      shape: shape,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: framed != null
          ? FrameBorder(
              piece:
                  parchment ? FramePiece.panelParchment : FramePiece.panelDark,
              material: framed.material,
              env: framed.env,
              pixel: framed.compactScale,
            )
          : RoundedRectangleBorder(borderRadius: radius, side: seamSide),
    ),
    chipTheme: ChipThemeData(
      shape: PixelChipBorder(side: seamSide),
      side: seamSide,
      // Font, size and the theme's ink (without it a chip's label is white on
      // the parchment in the light theme); the chip keeps its own fill for
      // selected and disabled.
      labelStyle: TextStyle(
        fontFamily: InkFonts.system,
        fontSize: 12,
        color: scheme.onSurface,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: framed != null
          ? FrameBorder(
              piece: FramePiece.dialog,
              material: framed.material,
              env: framed.env,
              pixel: framed.largeScale,
            )
          : RoundedRectangleBorder(borderRadius: radius, side: seamSide),
      titleTextStyle: TextStyle(
        fontFamily: InkFonts.display,
        fontSize: 24,
        color: scheme.onSurface,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        side: seamSide,
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: radius, side: seamSide),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(
        fontFamily: InkFonts.prose,
        fontSize: 15,
        color: scheme.onInverseSurface,
      ),
      shape: shape,
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: const OutlineInputBorder(borderRadius: radius),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: scheme.outline),
      ),
    ),
    listTileTheme: ListTileThemeData(iconColor: scheme.onSurfaceVariant),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: scheme.primary,
      textColor: scheme.onPrimary,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.outlineVariant,
      borderRadius: const BorderRadius.all(Radius.circular(2)),
    ),
    tooltipTheme: TooltipThemeData(
      // A tip stays until the next tap anywhere (2.10.551, the user: "no
      // timed one please"), Flutter's own pace in the tests.
      showDuration: tipStay(),
      textStyle: TextStyle(
        fontFamily: InkFonts.system,
        fontSize: 12,
        color: scheme.onInverseSurface,
      ),
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: radius,
      ),
    ),
  );
}

/// A story choice: a card of Cloth with a seam, its text in the prose
/// face. Only the story's choices are drawn this way; every other raised
/// button keeps the theme's own button look.
ButtonStyle inkChoiceStyle(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return ElevatedButton.styleFrom(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      side: BorderSide(color: scheme.outlineVariant),
    ),
    backgroundColor: scheme.surfaceContainer,
    foregroundColor: scheme.onSurface,
    disabledBackgroundColor: scheme.surfaceContainerLow,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    minimumSize: const Size(64, 52),
    textStyle: const TextStyle(
      fontFamily: InkFonts.prose,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.35,
    ),
  );
}

/// A dashed line down the left edge of a box: the stitched thread a
/// story page is sewn along, coloured by where the story is.
class StitchedEdgePainter extends CustomPainter {
  const StitchedEdgePainter({required this.color, this.width = 2});

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    const dash = 5.0;
    const gap = 4.0;
    final x = width / 2;
    for (var y = 0.0; y < size.height; y += dash + gap) {
      final end = (y + dash).clamp(0.0, size.height);
      canvas.drawLine(Offset(x, y), Offset(x, end), paint);
    }
  }

  @override
  bool shouldRepaint(StitchedEdgePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.width != width;
}

/// Every screen change in the app: the new page fades in over 180 ms while
/// sliding up 12 px, the old one holds still. With "reduce motion" on, the
/// pages just swap.
class InkPageTransitions extends PageTransitionsBuilder {
  const InkPageTransitions();

  /// How long a page takes to arrive.
  static const Duration duration = Duration(milliseconds: 180);

  /// How far the new page rises as it arrives, in logical pixels.
  static const double rise = 12;

  @override
  Duration get transitionDuration => duration;

  @override
  Duration get reverseTransitionDuration => duration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final eased = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: eased,
      child: AnimatedBuilder(
        animation: eased,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (1 - eased.value) * rise),
          child: child,
        ),
        child: child,
      ),
    );
  }
}
