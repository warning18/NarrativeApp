// The clan choice of a Level Up as a pantheon (v2.10.19x, the user's pictures
// docs/ux-shots/round-pantheon-c*): Art's temple in the cavern is the
// backdrop, the clans' banners hang between its columns, each with its name
// plate, its standing and its stats below on the steps. A tap on a banner
// lifts it in a small dark red glow, the others dim, the camera comes in on
// its bay and the clan's pouch opens (the three cards follow, as ever). The
// cloth of each banner is stretched to hang down the bay and sways slightly,
// out of step with its neighbours; Reduce Motion keeps it still and opens the
// pouch at once. Looks only: the pouches and what a tap does are the Tower's
// (TowerPouchStep's data, onOpen).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'tower_tabs_clear.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_pouch.dart';
import '../../l10n/app_locale.dart' show appLanguageProvider;
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../widgets/pixel_banner.dart' show clanBannerId;
import '../../providers/clans_provider.dart';
import 'ink/ink_kit.dart' show InkButton;
import 'ink/ink_palette.dart';
import 'tower_pouch_step.dart'
    show towerPouchHint, towerPouchLabel, towerPouchTint;

/// Art's pantheon C: 180 x 320 source pixels.
const String towerPantheonAsset =
    'assets/visuals/tower_pantheon/pantheon_c.png';

/// The voids between the temple's columns, in source pixels: their centres and
/// their width (a banner takes 16 of the 18).
const List<double> towerPantheonBays = [57.5, 89.5, 121.5];
const double towerPantheonBannerWidth = 16;

/// The four columns' centres, for a fourth clan (banners hung on the columns).
const List<double> towerPantheonColumns = [43, 72, 107, 137];

/// Whether [pouches] can hang in the pantheon: clans' pouches, one to four.
bool towerPantheonFits(List<TowerPouch> pouches) =>
    pouches.isNotEmpty &&
    pouches.length <= 4 &&
    pouches.every((p) => p.kind == TowerPouchKind.clan);

/// Where each banner hangs, in source pixels: [n] banners.
List<double> towerPantheonCentres(int n) => switch (n) {
      1 => [towerPantheonBays[1]],
      2 => [towerPantheonBays[0], towerPantheonBays[2]],
      3 => towerPantheonBays,
      _ => towerPantheonColumns,
    };

class TowerPantheon extends ConsumerStatefulWidget {
  const TowerPantheon({
    super.key,
    required this.pouches,
    required this.onOpen,
    this.standingLine,
    this.professionId = '',
    this.preferredStat = '',
    this.statPace = false,
  });

  final List<TowerPouch> pouches;
  final void Function(int index) onOpen;

  /// A clan's line under its banner (tower_oath_line.dart).
  final String Function(String clanId)? standingLine;
  final String professionId;
  final String preferredStat;

  /// The climb deals the clans' stat cards as v2.10.450 does.
  final bool statPace;

  @override
  ConsumerState<TowerPantheon> createState() => _TowerPantheonState();
}

class _TowerPantheonState extends ConsumerState<TowerPantheon>
    with TickerProviderStateMixin {
  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6000),
  );
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  /// The camera going from one banner to the next (0 at [_from], 1 at
  /// [_chosen]).
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: 1,
  );
  final Map<String, ui.Image> _images = {};

  /// The banner the camera is on, -1 for the whole temple; [_from] is the
  /// one it came from when it slid to the next.
  int _chosen = -1;
  int _from = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    for (final p in widget.pouches) {
      final id = clanBannerId(p.id);
      if (id == null || _images.containsKey(id)) continue;
      try {
        final data = await rootBundle.load('assets/visuals/banners/$id.png');
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        if (!mounted) return;
        setState(() => _images[id] = frame.image);
      } catch (_) {
        // A clan with no banner: its plate and hint stay, no cloth.
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.of(context).disableAnimations;
    if (still) {
      _sway.stop();
    } else if (!_sway.isAnimating) {
      _sway.repeat();
    }
  }

  @override
  void dispose() {
    _sway.dispose();
    _zoom.dispose();
    _slide.dispose();
    for (final i in _images.values) {
      i.dispose();
    }
    super.dispose();
  }

  /// A tap on a banner: the camera comes in on it and its clan's info shows,
  /// with Open and Back; nothing is opened yet.
  void _tap(int i) {
    if (_chosen >= 0) return;
    setState(() {
      _chosen = i;
      _from = i;
    });
    if (MediaQuery.of(context).disableAnimations) {
      _zoom.value = 1;
    } else {
      _zoom.forward();
    }
  }

  /// The next (or previous) banner: the camera slides to it.
  void _go(int d) {
    final n = widget.pouches.length;
    if (n < 2 || _chosen < 0) return;
    setState(() {
      _from = _chosen;
      _chosen = (_chosen + d + n) % n;
    });
    if (MediaQuery.of(context).disableAnimations) {
      _slide.value = 1;
    } else {
      _slide.forward(from: 0);
    }
  }

  /// Back to the whole temple.
  void _back() {
    if (MediaQuery.of(context).disableAnimations) {
      _zoom.value = 0;
      setState(() => _chosen = -1);
    } else {
      _zoom.reverse().whenComplete(() {
        if (mounted) setState(() => _chosen = -1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appLanguageProvider);
    final pouches = widget.pouches;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        // One scale for the picture: the temple (about 150 source pixels wide,
        // 250 tall) fits the room.
        final s = math.max(1.0, math.min(w / 150, h / 250));
        final imgW = 180 * s, imgH = 320 * s;
        final ox = (w - imgW) / 2;
        // The picture's foot at the room's foot (the floor reaches the bottom).
        final oy = h - imgH;
        double sx(double x) => ox + x * s;
        double sy(double y) => oy + y * s;
        final n = pouches.length;
        final centres = towerPantheonCentres(n);
        final bayed = n <= 3;
        final bannerSrcW = bayed ? towerPantheonBannerWidth : 14.0;
        final bannerW = bannerSrcW * s;
        final bannerH = 96 * s;

        Widget stackOf() {
          final kids = <Widget>[
            Positioned(
              left: ox,
              top: oy,
              width: imgW,
              height: imgH,
              child: Image.asset(
                towerPantheonAsset,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
              ),
            ),
          ];
          // The picture's top fades into the dark (a tall room leaves it bare
          // above, and the light's shaft must not start at a seam).
          kids.add(
            Positioned(
              left: ox,
              top: oy,
              width: imgW,
              height: 36 * s,
              child: const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [inkDeep, Color(0x00090A14)],
                    ),
                  ),
                ),
              ),
            ),
          );
          for (var i = 0; i < n; i++) {
            final p = pouches[i];
            final cx = sx(centres[i]);
            final on = _chosen == i, dim = _chosen >= 0 && !on;
            final img = _images[clanBannerId(p.id)];
            final tint = towerPouchTint(ref, p);
            final label = towerPouchLabel(ref, p);
            kids.add(
              Positioned(
                left: cx - bannerW / 2,
                top: sy(121) - (on ? 5 * s / 3 : 0),
                width: bannerW,
                child: GestureDetector(
                  key: Key('tower_pouch_$i'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _tap(i),
                  child: Semantics(
                    button: true,
                    label: label,
                    child: Opacity(
                      opacity: dim ? 0.4 : 1,
                      child: Column(
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              boxShadow: on
                                  ? [
                                      BoxShadow(
                                        color: inkBlack.withValues(alpha: 0.7),
                                        blurRadius: 16,
                                        spreadRadius: 2,
                                      ),
                                      BoxShadow(
                                        color: inkRedDeep.withValues(
                                          alpha: 0.85,
                                        ),
                                        blurRadius: 10,
                                      ),
                                    ]
                                  : const [],
                            ),
                            child: AnimatedBuilder(
                              animation: _sway,
                              builder: (context, _) => CustomPaint(
                                size: Size(bannerW, bannerH),
                                painter: _BannerPainter(
                                  img,
                                  MediaQuery.of(context).disableAnimations
                                      ? 0
                                      : (_sway.value + i * 0.33) % 1,
                                  bannerW / 64,
                                  tint,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          // Each banner's name, small, on the step under it (#1947: three
          // banners without a name, nothing saying they can be tapped). A tap
          // on it is a tap on its banner.
          final gap = n <= 1
              ? 40.0
              : [for (var i = 1; i < n; i++) centres[i] - centres[i - 1]]
                  .reduce(math.min);
          final plateW = gap * s - 6;
          for (var i = 0; i < n; i++) {
            final on = _chosen == i, dim = _chosen >= 0 && !on;
            kids.add(
              Positioned(
                left: sx(centres[i]) - plateW / 2,
                top: sy(121) + bannerH + 4 * s,
                width: plateW,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _tap(i),
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: dim ? 0.4 : 1,
                      child: Container(
                        key: Key('tower_pantheon_name_$i'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: inkBlack.withValues(alpha: 0.7),
                          border: Border.all(
                            color: on ? inkGold : inkSlate,
                            width: 1,
                          ),
                        ),
                        // One line, shrunk rather than broken (French, 320 dp,
                        // 1.3x text).
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            towerPouchLabel(ref, pouches[i]),
                            maxLines: 1,
                            softWrap: false,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: inkPaper,
                                  fontSize: 11,
                                  height: 1.1,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          return SizedBox(
            width: w,
            height: h,
            child: Stack(children: kids),
          );
        }

        return ClipRect(
          key: const Key('tower_pantheon'),
          child: ColoredBox(
            color: inkDeep,
            child: AnimatedBuilder(
              animation: Listenable.merge([_zoom, _slide]),
              builder: (context, _) {
                final t = Curves.easeInOut.transform(_zoom.value);
                Widget stack = stackOf();
                if (_chosen >= 0 && t > 0) {
                  final sl = Curves.easeInOut.transform(_slide.value);
                  final cx = sx(centres[_from]) +
                      (sx(centres[_chosen]) - sx(centres[_from])) * sl;
                  final zoom = 1 + 1.2 * t;
                  final move =
                      Matrix4.translationValues(w / 2 * t, h * 0.36 * t, 0)
                          .multiplied(Matrix4.diagonal3Values(zoom, zoom, 1))
                          .multiplied(
                            Matrix4.translationValues(
                              -cx * t,
                              -(sy(121) + bannerW) * t,
                              0,
                            ),
                          );
                  stack = Transform(
                    alignment: Alignment.topLeft,
                    transform: move,
                    child: stack,
                  );
                }
                return Stack(
                  children: [
                    stack,
                    Positioned(
                      left: 16,
                      top: 12,
                      right: 16,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 1 - _zoom.value,
                          // Clear of the bookmarks' tags (#1881: « Choisissez
                          // un » ran under them): beside, smaller, or below.
                          child: TowerTabsClear(
                            lines: [
                              (tr(ref, 'tower_pantheon_title'), _titleStyle),
                            ],
                            // Below the tags, the band stands centred over the
                            // temple, not stuck to the left.
                            centreBelow: true,
                            // On a calm dark band: the temple's roof and columns
                            // are pale (the playtest read white on white).
                            builder: (shrink) => Align(
                              alignment: Alignment.centerLeft,
                              child: DecoratedBox(
                                key: const Key('tower_pantheon_title_band'),
                                decoration: BoxDecoration(
                                  color: inkBlack.withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  child: _fitTitle(
                                    shrink,
                                    Text(
                                      tr(ref, 'tower_pantheon_title'),
                                      key: const Key('tower_pantheon_title'),
                                      maxLines: shrink ? 1 : null,
                                      style: _titleStyle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_chosen >= 0 && _zoom.value > 0.98)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: _info(context, _chosen),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// The zoomed clan's card: name, motto, what it stands for, the standing and
  /// the stats its card can give, then Back, the arrows and Open.
  Widget _info(BuildContext context, int i) {
    final p = widget.pouches[i];
    final language = ref.watch(appLanguageProvider);
    final faction = ref.watch(factionsProvider)[p.id];
    final motto = faction?.mottoFor(language).trim() ?? '';
    final stands = faction?.standsForIn(language).trim() ?? '';
    final many = widget.pouches.length > 1;
    TextStyle prose(Color c, {bool italic = false}) => TextStyle(
          fontFamily: InkFonts.prose,
          fontSize: 13,
          height: 1.25,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          color: c,
        );
    return Container(
      key: const Key('tower_pantheon_info'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: inkPaper,
        border: Border(
          top: BorderSide(color: towerPouchTint(ref, p), width: 4),
          left: const BorderSide(color: inkBlack, width: 2),
          right: const BorderSide(color: inkBlack, width: 2),
          bottom: const BorderSide(color: inkBlack, width: 2),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            towerPouchLabel(ref, p),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: InkFonts.display,
              fontSize: 18,
              color: inkOnPaper,
            ),
          ),
          if (motto.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                motto,
                textAlign: TextAlign.center,
                style: prose(inkOnPaper, italic: true),
              ),
            ),
          if (stands.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                stands,
                textAlign: TextAlign.center,
                style: prose(inkOnPaper),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              towerPouchHint(
                ref,
                p,
                widget.professionId,
                widget.preferredStat,
                pace: widget.statPace,
                standingLine: p.kind == TowerPouchKind.clan
                    ? widget.standingLine?.call(p.id)
                    : null,
              ),
              textAlign: TextAlign.center,
              style: prose(inkOnPaper),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkButton(
                  buttonKey: const Key('tower_pantheon_back'),
                  label: tr(ref, 'back'),
                  onPressed: _back,
                ),
              ),
              if (many)
                IconButton(
                  key: const Key('tower_pantheon_prev'),
                  onPressed: () => _go(-1),
                  icon: const Icon(Icons.chevron_left, color: inkOnPaper),
                ),
              if (many)
                IconButton(
                  key: const Key('tower_pantheon_next'),
                  onPressed: () => _go(1),
                  icon: const Icon(Icons.chevron_right, color: inkOnPaper),
                ),
              Expanded(
                child: InkButton(
                  buttonKey: const Key('tower_pantheon_open'),
                  label: tr(ref, 'tower_pouch_open'),
                  primary: true,
                  onPressed: () => widget.onOpen(i),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A banner with its plain cloth below the emblems stretched to [size]'s height
/// and a slow whole-pixel wave down it (more toward the tail), [phase] 0..1;
/// still when [phase] is 0 under Reduce Motion. [px] is a sprite pixel's size
/// on screen. Without its sprite, a plain flag in [tint].
class _BannerPainter extends CustomPainter {
  _BannerPainter(this.img, this.phase, this.px, this.tint);

  final ui.Image? img;
  final double phase, px;
  final Color tint;

  static const int _topRows = 107, _tailRows = 20, _step = 4;

  @override
  void paint(Canvas c, Size size) {
    final image = img;
    if (image == null) {
      c.drawRect(
        Offset.zero & size,
        Paint()..color = tint.withValues(alpha: 0.5),
      );
      return;
    }
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    final extraRows = (size.height / px - 128).round().clamp(0, 4000);
    double dy = 0;
    double offAt(double yPx) {
      final amp = (yPx / px) / 128;
      final w = math.sin(2 * math.pi * (phase - (yPx / px) / 110));
      return (w * amp * 1.3).round() * (px * 0.75).roundToDouble();
    }

    void rows(int from, int count) {
      for (var r = 0; r < count; r++) {
        c.drawImageRect(
          image,
          Rect.fromLTWH(0, (from + r).toDouble(), 64, 1),
          Rect.fromLTWH(offAt(dy), dy, size.width, px + 0.6),
          p,
        );
        dy += px;
      }
    }

    rows(0, _topRows);
    for (var k = 0; k < (extraRows / _step).ceil(); k++) {
      final h = math.min(_step, extraRows - k * _step) * px;
      c.drawImageRect(
        image,
        const Rect.fromLTWH(0, 107, 64, 1),
        Rect.fromLTWH(offAt(dy), dy, size.width, h + 0.6),
        p,
      );
      dy += h;
    }
    rows(_topRows + 1, _tailRows);
  }

  @override
  bool shouldRepaint(_BannerPainter old) =>
      old.phase != phase || old.img != img || old.px != px;
}

/// The pantheon's title.
const TextStyle _titleStyle = TextStyle(
  fontFamily: InkFonts.display,
  fontSize: 20,
  color: inkPaper,
  shadows: [Shadow(color: inkBlack, blurRadius: 4)],
);

/// [title] scaled down to its room on one line when [shrink].
Widget _fitTitle(bool shrink, Widget title) => shrink
    ? FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: title,
      )
    : title;
