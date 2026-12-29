// The hero alive (v2.10.173): Art's idle strip (nine frames since v2.10.267,
// about 130 ms each, with the head moving) and walk strip (six frames, about 100 ms each) of the hero's people
// and calling, in assets/visuals/heroes/anim. The hero walks in once, then
// stands and breathes. Nothing here changes a layout: the figure is drawn in
// the same square as today's still (48 px cells, the feet on the last row),
// and the still is what shows whenever the strips are missing, Reduce Motion
// is on, or the idle setting is off.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/combat_settings_provider.dart' show heroIdleAnimProvider;
import '../screens/tower/ink/ink_palette.dart' show inkBlack;
import '../screens/tower/ink/ink_sprites.dart';
import '../screens/tower/ink/ink_storm.dart' show towerFlash;

/// Tests turn the strips off (test/flutter_test_config.dart): a loop that
/// never ends would keep every pumpAndSettle waiting. The tests about the
/// hero's animation turn it back on.
bool heroAnimOn = true;

/// The idle strip: nine frames (v2.10.267, Art's head-animated idles: the
/// head nods and tilts, the body breathes), played ping-pong 0 to 8 and back
/// to 1 at about 260 ms a frame (half the first pace, the user on 2.10.548:
/// "idle animation is too quick"), so there is no jump at the end.
const int heroIdleFrames = 9;
const int heroWalkFrames = 6;
const int heroIdleFrameMs = 260;

/// The idle frame shown at [step] (one step each [heroIdleFrameMs]): 0, 1 ...
/// 8, 7 ... 1, 0, 1 ...
int heroIdleFrameAt(int step) {
  const n = 2 * (heroIdleFrames - 1);
  final i = step % n;
  return i < heroIdleFrames ? i : n - i;
}

const int heroWalkFrameMs = 100;

/// The folder of the strips.
const String heroAnimFolder = 'assets/visuals/heroes/anim/';

/// The strip of [people] and [calling] doing [what] ('idle' or 'walk'). The
/// human's walk is the one the side view already carries.
String heroAnimAsset(String people, String calling, String what) =>
    people == 'human' && what == 'walk'
        ? 'assets/visuals/heroes/${calling}_walk_east.png'
        : '$heroAnimFolder${people}_${calling}_${what}_east.png';

/// How many frames the walk strip of [people] and [calling] has (the human
/// rogue's has eight).
int heroWalkFramesOf(String people, String calling) =>
    people == 'human' && calling == 'rogue' ? 8 : heroWalkFrames;

/// The strips decoded once per file; null for a file that is not there.
class HeroAnimImages {
  HeroAnimImages._();

  static final Map<String, Future<ui.Image?>> _cache = {};

  static Future<ui.Image?> of(String asset, int frames, {required bool ink}) =>
      _cache.putIfAbsent('$asset#${ink ? 'ink' : 'plain'}', () async {
        try {
          if (ink) return await InkSprites.strip(asset, frames);
          final data = await rootBundle.load(asset);
          final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(),
          );
          return (await codec.getNextFrame()).image;
        } catch (_) {
          return null;
        }
      });
}

class HeroAnim extends ConsumerStatefulWidget {
  const HeroAnim({
    super.key,
    required this.raceId,
    required this.professionId,
    required this.still,
    this.size = 84,
    this.walkIn = false,
    this.walkInMs = 700,
    this.delayMs = 0,
    this.walkFrom = 1.2,
    this.fast = false,
    this.ink = false,
  });

  final String raceId, professionId;

  /// Today's still figure: shown when there is nothing to play.
  final Widget still;

  /// The side of the square the figure stands in (as the still's).
  final double size;

  /// Walks in once when the widget first stands, over [walkInMs] after
  /// [delayMs], from [walkFrom] figure-widths to the left. [fast] (the Tower's
  /// fast rounds) skips the walk and only breathes.
  final bool walkIn, fast;
  final int walkInMs, delayMs;
  final double walkFrom;

  /// The Tower's ink look: the strips recoloured like its other sprites.
  final bool ink;

  @override
  ConsumerState<HeroAnim> createState() => _HeroAnimState();
}

class _HeroAnimState extends ConsumerState<HeroAnim>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  ui.Image? _idle, _walk;
  bool _failed = false;
  final _pose = ValueNotifier<_Pose>(const _Pose.none());

  bool get _plays {
    if (!heroAnimOn || _failed) return false;
    if (!ref.read(heroIdleAnimProvider)) return false;
    return !MediaQuery.disableAnimationsOf(context);
  }

  bool get _walks => widget.walkIn && !widget.fast;

  int get _walkFrames => heroWalkFramesOf(widget.raceId, widget.professionId);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final people = widget.raceId, call = widget.professionId;
    final idle = await HeroAnimImages.of(
      heroAnimAsset(people, call, 'idle'),
      heroIdleFrames,
      ink: widget.ink,
    );
    final walk = _walks
        ? await HeroAnimImages.of(
            heroAnimAsset(people, call, 'walk'),
            heroWalkFramesOf(people, call),
            ink: widget.ink,
          )
        : null;
    if (!mounted) return;
    setState(() {
      _idle = idle;
      _walk = walk;
      _failed = idle == null;
    });
    if (idle != null && _plays) {
      _ticker = createTicker(_tick)..start();
    }
  }

  void _tick(Duration elapsed) {
    final ms = elapsed.inMilliseconds;
    final walkMs = _walk == null ? 0 : widget.walkInMs;
    final start = _walk == null ? 0 : widget.delayMs;
    if (ms < start) {
      _pose.value = const _Pose(hidden: true);
    } else if (ms < start + walkMs) {
      final k = (ms - start) / walkMs;
      _pose.value = _Pose(
        walking: true,
        frame: ((ms - start) ~/ heroWalkFrameMs) % _walkFrames,
        // Ease out: the hero slows as they arrive.
        dx: -widget.walkFrom * (1 - k) * (1 - k),
      );
    } else {
      _pose.value = _Pose(
        frame: heroIdleFrameAt((ms - start - walkMs) ~/ heroIdleFrameMs),
      );
    }
  }

  @override
  void didUpdateWidget(HeroAnim old) {
    super.didUpdateWidget(old);
    if (old.raceId != widget.raceId ||
        old.professionId != widget.professionId) {
      _ticker?.dispose();
      _ticker = null;
      _idle = _walk = null;
      _failed = false;
      _pose.value = const _Pose.none();
      _load();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _pose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final idle = _idle;
    if (idle == null || _ticker == null) {
      // Loading a walk-in: nothing yet, so the figure does not pop then walk.
      if (!_failed && _walks && heroAnimOn && _idle == null) {
        return SizedBox.square(dimension: widget.size);
      }
      return widget.still;
    }
    return SizedBox.square(
      dimension: widget.size,
      child: ValueListenableBuilder<_Pose>(
        valueListenable: _pose,
        builder: (context, pose, _) => pose.hidden
            ? const SizedBox.shrink()
            : Transform.translate(
                offset: Offset(pose.dx * widget.size, 0),
                child: CustomPaint(
                  key: Key(pose.walking ? 'hero_anim_walk' : 'hero_anim_idle'),
                  painter: _StripPainter(
                    pose.walking ? (_walk ?? idle) : idle,
                    pose.walking ? _walkFrames : heroIdleFrames,
                    pose.frame,
                    widget.ink,
                  ),
                ),
              ),
      ),
    );
  }
}

@immutable
class _Pose {
  const _Pose({
    this.hidden = false,
    this.walking = false,
    this.frame = 0,
    this.dx = 0,
  });
  const _Pose.none() : this();

  final bool hidden, walking;
  final int frame;
  final double dx;

  @override
  bool operator ==(Object other) =>
      other is _Pose &&
      other.hidden == hidden &&
      other.walking == walking &&
      other.frame == frame &&
      other.dx == dx;

  @override
  int get hashCode => Object.hash(hidden, walking, frame, dx);
}

class _StripPainter extends CustomPainter {
  _StripPainter(this.image, this.frames, this.frame, this.ink)
      : super(repaint: ink ? towerFlash : null);

  final ui.Image image;
  final int frames, frame;
  final bool ink;

  @override
  void paint(Canvas canvas, Size size) {
    final fw = image.width / frames;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(fw * frame, 0, fw, image.height.toDouble()),
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false
        // Lightning turns the Tower's figures to silhouettes.
        ..colorFilter = ink && towerFlash.value > 0.25
            ? const ColorFilter.mode(inkBlack, BlendMode.srcATop)
            : null,
    );
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.image != image || old.frame != frame || old.frames != frames;
}
