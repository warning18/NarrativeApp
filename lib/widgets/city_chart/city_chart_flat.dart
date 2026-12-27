// The flat style of the city plans (the maps' art pass, the user's pick of
// 7 December 2026: smooth shapes, flat colours, one ink line, pixel marks):
// which towns wear it, the shared palette it snaps to, and its 16 px marks
// (placeholders until Art's set).
import 'dart:ui';

import '../../screens/tower/ink/ink_palette.dart' show inkDark;

/// The towns drawn in the flat style, by their city plan's id. The others
/// keep the earlier drawing until their own PR.
const Set<String> cityChartFlatTowns = {'saltmouth'};

/// The ink of every outline.
const Color cityChartInk = Color(0xFF0A0807);

/// Night's sea: the ink palette's dark blue-green (UX's choice; an indigo
/// sat too close to the night sky's violet for sea and land to part).
const Color cityChartNightSea = inkDark;

/// The outline round a held district, in its holder's colour, in screen
/// pixels (UX's choice: no tint on the blocks, an outline instead).
const double cityChartHolderOutline = 2;

class CityChartFlat {
  /// The shared palette (art/pixellab-icons/shared_palette.json).
  static const List<int> shared = [
    0xFF0A0807,
    0xFFFAF2DA,
    0xFFA5302A,
    0xFFA84E12,
    0xFF226565,
    0xFF3D7A2C,
    0xFF6B6356,
    0xFFA8A194,
    0xFFCFC4AE,
    0xFFD9544D,
    0xFFE0762B,
    0xFFF2C14E,
    0xFF8A5A00,
    0xFF7DBE6A,
    0xFF3B3743,
    0xFF4FB0B0,
    0xFFA987EA,
    0xFF6A4FB0,
    0xFFB79C6E,
    0xFFB0937A,
    0xFF887051,
    0xFF7B705A,
    0xFF4E4B47,
    0xFF483634,
    0xFF28282E,
    0xFF000000,
    0xFF18121C,
    0xFF2E1E0E,
    0xFF96762E,
    0xFF644C2C,
    0xFF3C8C6E,
    0xFF82CEAA,
    0xFF967048,
    0xFFD6B032,
    0xFF2D528A,
    0xFFFFFFFF,
    0xFF4A6337,
    0xFFF0D448,
    0xFF9C9688,
    0xFF96D2EB,
    0xFFB0441E,
    0xFF4682AA,
    0xFFE8E0C8,
    0xFFBE9628,
    0xFFCDC9C1,
    0xFF462E1C,
    0xFF482E63,
    0xFF8A92A0,
    0xFFD6B480,
    0xFF2C2044,
    0xFF7D766B,
    0xFF8C3418,
    0xFF6896C7,
    0xFF464C5A,
    0xFFC4A34A,
    0xFFDCFFE6,
    0xFF62687C,
    0xFFDE6828,
    0xFFFFF096,
    0xFFD6DCE6,
    0xFF805CA8,
    0xFFBAB4A6,
    0xFF2A5A2A,
  ];

  /// The nearest colour of the shared palette.
  static Color snap(Color c) {
    var best = shared.first, bestD = 1e18;
    for (final v in shared) {
      final o = Color(v);
      final d =
          (o.r - c.r) * (o.r - c.r) * 0.3 +
          (o.g - c.g) * (o.g - c.g) * 0.59 +
          (o.b - c.b) * (o.b - c.b) * 0.11;
      if (d < bestD) {
        bestD = d;
        best = v;
      }
    }
    return Color(best);
  }

  static const List<String> here = [
    '......1111......',
    '.....144441.....',
    '....14444441....',
    '...1444444441...',
    '...1444114441...',
    '...1441551441...',
    '...1441551441...',
    '...1444114441...',
    '....14444441....',
    '.....144441.....',
    '......1441......',
    '......1441......',
    '.......11.......',
    '................',
    '................',
    '................',
  ];
  static const List<String> lock = [
    '................',
    '.....111111.....',
    '....12222221....',
    '...1221111221...',
    '...121....121...',
    '...121....121...',
    '..111111111111..',
    '..133333333331..',
    '..133331133331..',
    '..133311113331..',
    '..133331133331..',
    '..133331133331..',
    '..133333333331..',
    '..111111111111..',
    '................',
    '................',
  ];
  static const List<String> unknown = [
    '................',
    '....1111111.....',
    '...122222221....',
    '..12221112221...',
    '..1221...1221...',
    '..111...12221...',
    '.......12221....',
    '......12221.....',
    '.....12221......',
    '.....1221.......',
    '.....1111.......',
    '.....1221.......',
    '.....1221.......',
    '.....1111.......',
    '................',
    '................',
  ];
}
