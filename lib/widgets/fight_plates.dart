// The fight's background pictures (Art's PixelLab plates, 180 x 320, palette
// PNG8, no figures): a stage that has a picture wears it, and a place's
// region can have a picture of its own (the city road of Saltmouth is not the
// city road of Alster), so a place looks the same in its fight and in its
// story scenes. The day's weather, the anomalies and the hour's veil stay
// code over the picture; fight_pixel_stage.dart's painter stays for a picture
// that is not loaded yet.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show BuildContext, Color, InheritedWidget;
import 'package:flutter/services.dart';

import '../combat/field_anomaly.dart' show FightStage;

const String _dir = 'assets/visuals/fight_plates';

/// The picture of [stage] at the settlement [settlementId] (the `location`
/// level of the geography: 'saltmouth', 'candlehold'...) or the place
/// [placeId] itself. Every stage has one; a place whose region has a picture
/// of its own (a stage's version) wears that, every other place the stage's
/// shared picture.
String fightPlateAsset(
  FightStage stage,
  String? settlementId, {
  String? placeId,
}) {
  bool at(Set<String> ids) =>
      ids.contains(settlementId) || ids.contains(placeId);
  final version = switch (stage) {
    FightStage.cityRoad when settlementId == 'saltmouth' =>
      'cityroad_saltmouth',
    // The Reliquary and the Ashen Quarter: the grey frost towns.
    FightStage.cityRoad when at(const {'black_reliquary', 'ashen_quarter'}) =>
      'cityroad_frost',
    FightStage.cityRoad when settlementId == 'candlehold' =>
      'cityroad_candlehold',
    FightStage.cityRoad when settlementId == 'white_anchorage' =>
      'cityroad_whiteanchorage',
    FightStage.glass
        when at(const {
          'greyhithe',
          'hollow_shore',
          'beyond_the_tear',
          'white_fleet_grave',
        }) =>
      'glass_greyhithe',
    FightStage.ash when settlementId == 'emberwick' => 'ash_emberwick',
    FightStage.terraces when settlementId == 'akagiri' => 'terraces_akagiri',
    FightStage.waves when settlementId == 'the_crossing' => 'waves_crossing',
    FightStage.hall when at(const {'drowned_cloister', 'alster_undercroft'}) =>
      'hall_wet',
    _ => null,
  };
  if (version != null) return '$_dir/$version.png';
  final stem = switch (stage) {
    FightStage.fields => 'fields',
    FightStage.dunes => 'dunes',
    FightStage.saltFlats => 'saltflats',
    FightStage.waves => 'waves',
    FightStage.ash => 'ash',
    FightStage.terraces => 'terraces',
    FightStage.cliffs => 'cliffs',
    FightStage.reeds => 'reeds',
    FightStage.snow => 'snow',
    FightStage.glass => 'glass',
    FightStage.hall => 'hall',
    FightStage.cityRoad => 'cityroad',
    FightStage.shipDeck => 'shipdeck',
    FightStage.ruins => 'ruins',
    FightStage.woods => 'woods',
    FightStage.ford => 'ford',
    FightStage.burntFields => 'burnt',
    FightStage.oasis => 'oasis',
    FightStage.caravanRoad => 'caravanroad',
    FightStage.quay => 'quay',
    FightStage.pass => 'pass',
  };
  return '$_dir/$stem.png';
}

/// How a fight is dressed whatever its stage (the Tower's): the picture it
/// wears ([asset]), the stage whose ground skin the dice board takes
/// ([boardStage]) and the floor named in the ground line. Put above the
/// FightScreen. A look only: the stage the rules read is not changed.
class FightPlateOverride extends InheritedWidget {
  const FightPlateOverride({
    super.key,
    required this.asset,
    required this.boardStage,
    required this.floor,
    required super.child,
  });

  final String asset;
  final FightStage boardStage;
  final int floor;

  static FightPlateOverride? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FightPlateOverride>();

  @override
  bool updateShouldNotify(FightPlateOverride old) =>
      old.asset != asset || old.boardStage != boardStage || old.floor != floor;
}

/// The pictures, decoded once. [loaded] changes when one arrives.
abstract final class FightPlateImages {
  static final Map<String, ui.Image> _images = {};
  static final Map<String, Color> _tints = {};
  static final Map<String, Future<void>> _loading = {};
  static final ValueNotifier<int> loaded = ValueNotifier(0);

  /// How many decoded plates stay kept: the fight's, the next floor's and a
  /// spare; the oldest is let go past that (a climb of 30 floors kept them
  /// all before, some 28 MB). A painter still holding one keeps it alive.
  static const int keep = 4;

  /// [asset]'s image, or null while it loads (a call starts the load).
  static ui.Image? of(String asset) {
    final got = _images.remove(asset);
    if (got == null) {
      ready(asset);
      return null;
    }
    // Used: the newest again (a map keeps its insertion order).
    _images[asset] = got;
    return got;
  }

  /// Done once [asset] is decoded (or found missing): the Tower's climb
  /// waits on it, so the fight opens on its picture.
  static Future<void> ready(String asset) => _images.containsKey(asset)
      ? Future.value()
      : _loading.putIfAbsent(asset, () => _load(asset));

  /// Where the fight's page last laid a brutalist plate's floor row (dp
  /// from the page's top), by plate: the walk on after a win starts from the
  /// page's own framing (tower_transition.dart).
  static final Map<String, double> floorYs = {};

  /// The plates decoded and kept now, oldest first (tests).
  static Iterable<String> get kept => _images.keys;

  static void _keep(String asset, ui.Image image) {
    _images.remove(asset);
    _images[asset] = image;
    while (_images.length > keep) {
      final oldest = _images.keys.first;
      _images.remove(oldest);
      _tints.remove(oldest);
      // Loaded again if it is asked for again.
      _loading.remove(oldest);
    }
  }

  static Future<void> _load(String asset) async {
    try {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      final tint = await _groundTintOf(image);
      if (tint != null) _tints[asset] = tint;
      _keep(asset, image);
      loaded.value++;
    } catch (_) {
      // A missing file leaves the stage to its code painter.
    }
  }

  /// The colour of [asset]'s ground (the mean of its lowest third), for the
  /// dice board to lean towards; null until it is loaded.
  static Color? tintOf(String asset) => _tints[asset];

  /// How far the dice board leans to its picture's ground (0 to 1): the
  /// night and dusk versions lean further, their board being a day colour.
  static double leanOf(String asset) => switch (asset) {
        '$_dir/waves_crossing.png' => 0.72,
        '$_dir/glass_greyhithe.png' => 0.62,
        _ => 0.38,
      };

  /// An extra veil over the lower part of the screen, for a picture whose
  /// floor holds something bright where the log row sits (the kiln's fire).
  static double floorVeilOf(String asset) => switch (asset) {
        '$_dir/ash_emberwick.png' => 0.85,
        _ => 0,
      };

  static Future<Color?> _groundTintOf(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return null;
    final from = image.height * 2 ~/ 3;
    var r = 0, g = 0, b = 0, n = 0;
    for (var y = from; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final i = (y * image.width + x) * 4;
        r += data.getUint8(i);
        g += data.getUint8(i + 1);
        b += data.getUint8(i + 2);
        n++;
      }
    }
    if (n == 0) return null;
    return Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
  }

  static void reset() {
    _images.clear();
    _tints.clear();
    _loading.clear();
  }
}
