// Art's element overlays behind the fight's element words (v2.10.338, the
// user's pick): fire behind BURNING!, a bolt either side of SHOCKED!, an ice
// ring round FROZEN!. Each is a strip of eight frames of 128 x 64 pixels
// (assets/visuals/pixel_fx/fx_element_*.png, the middle empty for the word);
// the word keeps its place and is drawn on top. The strips loop while the word
// lives; Reduce Motion shows the first frame, still.
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;

import 'effect_word.dart' show EffectWordKind;

/// The strip behind a word of [kind], or null when the word has none.
String? effectOverlayStrip(EffectWordKind kind) => switch (kind) {
      EffectWordKind.burn => 'fx_element_fire',
      EffectWordKind.shocked => 'fx_element_shock',
      EffectWordKind.frozen => 'fx_element_frost',
      _ => null,
    };

/// How wide a frame draws against the letters' width: the word fills the
/// empty middle of the frame (a little under half of it).
const double effectOverlayWidthPerText = 2.2;

/// The frames of a strip and their size.
const int effectOverlayFrames = 8;
const double effectOverlayFrameW = 128;
const double effectOverlayFrameH = 64;

/// How long a frame shows (about 12 frames a second).
const double effectOverlayFrameMs = 85;

/// The frame to show [t] ms into the word ([still]: Reduce Motion, the first).
int effectOverlayFrameAt(double t, {required bool still}) =>
    still ? 0 : (t / effectOverlayFrameMs).floor() % effectOverlayFrames;

/// The decoded strips, loaded the first time a word that has one is asked
/// for (the word's own lead time covers the load; until then it plays bare).
class EffectOverlays {
  static final Map<String, ui.Image> _images = {};
  static final Set<String> _loading = {};

  /// The strip's image, or null while it is not loaded.
  static ui.Image? imageOf(EffectWordKind kind) {
    final name = effectOverlayStrip(kind);
    return name == null ? null : _images[name];
  }

  /// Starts loading the strip of [kind] (once).
  static void preload(EffectWordKind kind) {
    final name = effectOverlayStrip(kind);
    if (name == null || _images.containsKey(name) || !_loading.add(name)) {
      return;
    }
    () async {
      try {
        final data = await rootBundle.load('assets/visuals/pixel_fx/$name.png');
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        final frame = await codec.getNextFrame();
        _images[name] = frame.image;
      } catch (_) {
        // No strip: the word plays bare.
      } finally {
        _loading.remove(name);
      }
    }();
  }

  /// Forgets the loaded strips (tests).
  static void clear() {
    _images.clear();
    _loading.clear();
  }
}
