// The pouch backs as a tattoo (the user: "sigils like tattoos from Samoa,
// Tonga or Thailand", "the same cream as the centre"): Art's tiles
// (assets/visuals/tower_tattoo/, ink and grey on transparent, 16 px) laid as
// one band round the card, the corners mitred, a spine of diamonds from a
// spearhead cap at each end, and a small yantra on each side of the picture.
// Drawn at one source pixel to a logical pixel, nearest-neighbour. The rarity
// is [TowerHalo]'s, round the card, as ever. Looks only.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Whether the pouch backs wear the tattoo (the user: "yes, ship it"; a switch
/// for pictures and tests).
final ValueNotifier<bool> towerTattooBack = ValueNotifier(true);

/// The cream of the tiles' card (Art's board).
const Color towerTattooCream = Color(0xFFE7D5B3);

/// The six tiles, decoded.
class TowerTattooTiles {
  const TowerTattooTiles(
    this.band,
    this.corner,
    this.cap,
    this.spine,
    this.yantra1,
    this.yantra2,
  );

  final ui.Image band, corner, cap, spine, yantra1, yantra2;

  static TowerTattooTiles? _cache;
  static Future<TowerTattooTiles>? _loading;

  /// The tiles, decoded once.
  static Future<TowerTattooTiles> load() =>
      _cache != null ? Future.value(_cache) : (_loading ??= _read());

  static Future<ui.Image> _one(String name) async {
    final data = await rootBundle.load('assets/visuals/tower_tattoo/$name.png');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    return (await codec.getNextFrame()).image;
  }

  static Future<TowerTattooTiles> _read() async {
    final t = TowerTattooTiles(
      await _one('band'),
      await _one('corner'),
      await _one('cap'),
      await _one('spine'),
      await _one('yantra1'),
      await _one('yantra2'),
    );
    return _cache = t;
  }
}

/// The back's pattern, [size] its box (108 wide).
class TowerTattooBack extends StatefulWidget {
  const TowerTattooBack({super.key, required this.size});

  final Size size;

  @override
  State<TowerTattooBack> createState() => _TowerTattooBackState();
}

class _TowerTattooBackState extends State<TowerTattooBack> {
  TowerTattooTiles? _tiles;

  @override
  void initState() {
    super.initState();
    TowerTattooTiles.load().then((t) {
      if (mounted) setState(() => _tiles = t);
    });
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: widget.size,
        painter: _TattooPainter(_tiles),
        child: const SizedBox.expand(),
      );
}

class _TattooPainter extends CustomPainter {
  _TattooPainter(this.t);

  final TowerTattooTiles? t;

  static const double _u = 16;

  @override
  void paint(Canvas c, Size size) {
    c.drawRect(Offset.zero & size, Paint()..color = towerTattooCream);
    final tiles = t;
    if (tiles == null) return;
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    void tile(
      ui.Image im,
      Offset at, {
      double turns = 0,
      bool flipX = false,
      bool flipY = false,
    }) {
      c.save();
      final w = im.width.toDouble(), h = im.height.toDouble();
      c.translate(at.dx + w / 2, at.dy + h / 2);
      c.rotate(turns * 3.141592653589793 / 2);
      c.scale(flipX ? -1 : 1, flipY ? -1 : 1);
      c.drawImage(im, Offset(-w / 2, -h / 2), p);
      c.restore();
    }

    final w = size.width, h = size.height;
    // The band along the top and the foot, between the corners; the corners
    // mitred, turned for each of the four.
    c.save();
    c.clipRect(Offset.zero & size);
    for (var x = _u; x < w - _u; x += _u) {
      tile(tiles.band, Offset(x, 0));
      tile(tiles.band, Offset(x, h - _u), flipY: true);
    }
    // The sides: the band turned a quarter, down each edge.
    for (var y = _u; y < h - _u; y += _u) {
      tile(tiles.band, Offset(0, y), turns: -1);
      tile(tiles.band, Offset(w - _u, y), turns: 1);
    }
    tile(tiles.corner, Offset.zero);
    tile(tiles.corner, Offset(w - _u, 0), flipX: true);
    tile(tiles.corner, Offset(0, h - _u), flipY: true);
    tile(tiles.corner, Offset(w - _u, h - _u), flipX: true, flipY: true);
    // The spine on the centre line, a spearhead at each end, a yantra beside.
    final cx = w / 2 - _u / 2;
    tile(tiles.cap, Offset(cx, _u), turns: 1);
    tile(tiles.cap, Offset(cx, h - 2 * _u), turns: -1);
    final top = 2 * _u, bottom = h - 2 * _u;
    for (var y = top; y < h * 0.27; y += _u) {
      tile(tiles.spine, Offset(cx, y));
    }
    for (var y = bottom - _u; y > h * 0.73; y -= _u) {
      tile(tiles.spine, Offset(cx, y));
    }
    final y1 = tiles.yantra1;
    tile(y1, Offset(w / 2 - y1.width / 2, h * 0.27 + 2));
    tile(y1, Offset(w / 2 - y1.width / 2, h * 0.73 - y1.height - 2));
    c.restore();
  }

  @override
  bool shouldRepaint(_TattooPainter old) => old.t != t;
}
