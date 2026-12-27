// QA: how much a weather layer washes a picture, and the most it may. The
// measure and its numbers are those of test/qa_tower_fight_weather_test.dart
// (the user's feedback on v2.10.56: fog in slabs across a Tower fight and its
// Roll Dice button), moved here so that test/qa_tower_weather_layer_test.dart
// judges the Tower's other screens by the same rule: a weather layer may fall
// over a screen, but it must not wash it.
//
//  - the controls (in a fight, the bottom action bar) are the player's: the
//    weather changes at most a few of their pixels;
//  - no row of the screen is covered edge to edge (a slab or a tint has a
//    hard top and bottom edge and a whole width; motes, veils and rain do
//    not);
//  - the weather as a whole changes only a small part of the screen.
import 'dart:math';
import 'dart:typed_data';

/// The most of the screen the weather may change (pixels changed by more
/// than 24 of 255).
const double weatherWashScreenCap = 0.30;

/// The most of the controls (the action bar) it may change.
const double weatherWashBarCap = 0.05;

/// The tallest slab it may draw, in rows.
const int weatherWashSlabRows = 20;

/// What the weather did to a picture, against the clear one.
class WeatherWash {
  WeatherWash(this.screen, this.bar, this.barMax, this.slab);
  final double screen; // share of pixels changed by more than 24 of 255
  final double bar; // the same inside the action bar (the controls)
  final int barMax; // the largest change inside the bar
  // The tallest slab: rows in a row where more than half of the width is one
  // unbroken run changed by more than 40 (a motes' dash is 60 px, a veil
  // changes a dark picture by 20 or so, a panel's frame is a few rows high).
  final int slab;
  @override
  String toString() =>
      'screen ${(screen * 100).toStringAsFixed(1)}%, bar ${(bar * 100).toStringAsFixed(1)}% (max $barMax), tallest slab $slab rows';
}

/// The wash of [sky] against [clear], two RGBA pictures [width] by [height];
/// [inBar] says which pixels are the controls'.
WeatherWash weatherWash(
  Uint8List clear,
  Uint8List sky,
  int width,
  int height,
  bool Function(int x, int y) inBar,
) {
  int diff(int x, int y) {
    final i = (y * width + x) * 4;
    return max(
      (clear[i] - sky[i]).abs(),
      max((clear[i + 1] - sky[i + 1]).abs(), (clear[i + 2] - sky[i + 2]).abs()),
    );
  }

  var changed = 0, inside = 0, barPixels = 0, barMax = 0;
  var slab = 0, tall = 0;
  for (var y = 0; y < height; y++) {
    var run = 0, longest = 0;
    for (var x = 0; x < width; x++) {
      final d = diff(x, y);
      if (d > 24) changed++;
      run = d > 40 ? run + 1 : 0;
      longest = max(longest, run);
      if (inBar(x, y)) {
        barPixels++;
        if (d > 24) inside++;
        if (d > barMax) barMax = d;
      }
    }
    tall = longest > width / 2 ? tall + 1 : 0;
    slab = max(slab, tall);
  }
  return WeatherWash(
    changed / (width * height),
    barPixels == 0 ? 0 : inside / barPixels,
    barMax,
    slab,
  );
}

/// What is wrong with the wash [e] of the weather [name]: over a cap.
List<String> weatherWashFaults(String name, WeatherWash e) => [
      if (e.bar > weatherWashBarCap) '$name covers the action bar: $e',
      if (e.slab > weatherWashSlabRows) '$name draws a slab over the board: $e',
      if (e.screen > weatherWashScreenCap) '$name washes the screen: $e',
    ];

/// [picture] (RGBA) with [layer] (premultiplied RGBA, the same size) laid
/// over it.
Uint8List weatherOver(Uint8List picture, Uint8List layer) {
  final out = Uint8List.fromList(picture);
  for (var i = 0; i < out.length; i += 4) {
    final a = layer[i + 3];
    if (a == 0) continue;
    for (var c = 0; c < 3; c++) {
      out[i + c] = min(255, layer[i + c] + (picture[i + c] * (255 - a)) ~/ 255);
    }
  }
  return out;
}
