// The big showpieces drawn by code over the existing strips (v2.10.298, the
// user: "build all 6 showpieces"): the meteor shower, the shadow clones, the
// scalding tempest, the great volley, the tendril drain and the berserk
// cleave. Each is a plan (its strips, its flashes, whether it lands hard) and a
// scene drawn over it: streaks, smoke, a wave, a rain of arrows, a tendril, a
// red edge. No new strip.
part of 'painted_fx.dart';

/// The skills that play a showpiece: their effect, element and chain.
const Map<String, PaintedFx> showFxMap = {
  'mage_meteor': PaintedFx('show_meteor', 'Fire'),
  'blazing_shadow': PaintedFx('show_shadow', 'Fire'),
  'mage_scalding_tempest': PaintedFx('show_tempest', 'Water'),
  // Two waves of arrows, then the giant one: three bursts, each its own number.
  'ranger_deadeye_volley': PaintedFx('show_volley', 'Wind', split: 3, gap: 330),
  'void_drain': PaintedFx('show_drain', 'Void'),
  'orc_berserk_rage': PaintedFx('show_berserk', 'Fire'),
  // The painted showpieces (Art's strips, v2.10.302).
  'void_blast': PaintedFx('show_skeletons', 'Void'),
  'warrior_matriarch_reckoning': PaintedFx('show_hand', 'None'),
  'venomous_ambush': PaintedFx('show_serpent', 'Earth'),
  'ranger_call_of_the_wilds': PaintedFx('show_wolves', 'Earth'),
  'warrior_reaping_whirl': PaintedFx('show_scythe', 'None'),
  // The shield bash (v2.10.303, the user: "a shield hitting the target"): the
  // shield itself flies off the arm and slams into the foe.
  'warrior_shield_bash': PaintedFx('show_bash', 'None'),
};

/// The plan of the showpiece [effect] for burst [step] of [of].
PaintedPlan showPlanOf(
  String effect,
  int step,
  int of,
  String element, [
  String? mix,
]) {
  switch (effect) {
    case 'show_meteor':
      return const PaintedPlan(
        1700,
        650,
        [
          PaintedLayer('fx_meteor', 150, 1050),
          PaintedLayer('fx_burst', 380, 1000, dx: -1.3, dy: 0.3, scale: 0.6),
          PaintedLayer('fx_burst', 520, 1140, dx: 1.3, dy: 0.25, scale: 0.6),
        ],
        flashes: [(650, 790, 0.9)],
        hard: true,
        nudgeDown: true,
        crack: true,
        script: 'meteor',
      );
    case 'show_shadow':
      return const PaintedPlan(
        2000,
        1000,
        [
          PaintedLayer(
            'fx_fireball_comet',
            650,
            1000,
            move: PaintedMove.comet,
            f0: 1,
            f1: 5,
            fromTarget: true,
            dx: 1.0,
            dy: -0.1,
          ),
          PaintedLayer('fx_burst', 1000, 1900),
        ],
        flashes: [(1000, 1100, 0.6)],
        script: 'shadow',
      );
    case 'show_tempest':
      return const PaintedPlan(
        1800,
        800,
        [PaintedLayer('fx_splash', 700, 1300, scale: 1.4)],
        flashes: [(800, 900, 0.4)],
        script: 'tempest',
      );
    case 'show_volley':
      final big = of > 1 && step == of - 1;
      return big
          ? const PaintedPlan(
              1200,
              560,
              [],
              flashes: [(560, 680, 0.9)],
              hard: true,
              nudgeDown: true,
              script: 'volley_big',
            )
          : PaintedPlan(
              900,
              420,
              const [],
              flashes: const [(420, 480, 0.3)],
              script: step.isEven ? 'volley_a' : 'volley_b',
            );
    case 'show_bash':
      return const PaintedPlan(
        760,
        230,
        [],
        flashes: [(230, 300, 0.55)],
        hard: true,
        script: 'bash',
      );
    case 'show_drain':
      return const PaintedPlan(
        1500,
        600,
        [],
        flashes: [(600, 700, 0.3)],
        script: 'drain',
      );
    case 'show_berserk':
      return strokePlanOf('stroke_heavy', 3, 0, 'Fire').withScript('berserk');
    case 'show_skeletons':
      // The ground cracks, arms and skulls claw up round the foe and heap into
      // a mound; with the giant foot's stamp first, they rise from its crack.
      final t = mix == 'foot' ? 480 : 0;
      return PaintedPlan(
        1700 + t,
        650 + t,
        [
          if (mix == 'foot') ...const [
            PaintedLayer(
              'fx_giant_foot',
              0,
              560,
              scale: 0.85,
              move: PaintedMove.fall,
              f0: 0,
              f1: 1,
              fadeFrom: 380,
            ),
            PaintedLayer('fx_dust', 330, 900, side: -1, scale: 0.8),
            PaintedLayer(
              'fx_dust',
              330,
              900,
              side: 1,
              mirror: true,
              scale: 0.8,
            ),
          ],
          PaintedLayer(
            'fx_ground_crack',
            t,
            600 + t,
            move: PaintedMove.feet,
            scale: 2.2,
          ),
          for (final (i, dx) in const [-0.55, 0.5, -0.28, 0.28, 0.0].indexed)
            PaintedLayer(
              'fx_skel_arm',
              120 + t + i * 70,
              760 + t + i * 70,
              move: PaintedMove.feet,
              dx: dx,
              scale: 0.8,
            ),
          for (final (i, dx) in const [-0.4, 0.4, 0.0].indexed)
            PaintedLayer(
              'fx_skel_skull',
              380 + t + i * 90,
              900 + t + i * 90,
              move: PaintedMove.feet,
              dx: dx,
              dy: 0.05,
              scale: 0.55,
            ),
          PaintedLayer(
            'fx_skel_mound',
            520 + t,
            1500 + t,
            move: PaintedMove.feet,
            scale: 1.0,
            fadeFrom: 1200 + t,
          ),
        ],
        flashes: [(650 + t, 760 + t, 0.35)],
      );
    case 'show_hand':
      // The giant hand reaches in behind the hero and closes on a giant sword;
      // one enormous straight cut across the line, then the hand fades. With
      // the earth in the hero's hands the ground splits along the cut.
      return PaintedPlan(
        1500,
        820,
        [
          const PaintedLayer(
            'fx_hand_open',
            0,
            520,
            onSource: true,
            dy: -0.45,
            scale: 1.7,
            fadeFrom: 400,
          ),
          const PaintedLayer(
            'fx_hand_sword',
            420,
            1250,
            onSource: true,
            dx: 0.9,
            dy: -0.4,
            scale: 2.4,
            fadeFrom: 1000,
          ),
          if (mix == 'crack') ...const [
            PaintedLayer(
              'fx_ground_crack',
              820,
              1500,
              move: PaintedMove.feet,
              dx: -0.9,
              scale: 2.4,
            ),
            PaintedLayer(
              'fx_ground_crack',
              860,
              1500,
              move: PaintedMove.feet,
              dx: 0.1,
              scale: 2.4,
            ),
            PaintedLayer(
              'fx_ground_crack',
              900,
              1500,
              move: PaintedMove.feet,
              dx: 1.1,
              scale: 2.4,
            ),
            PaintedLayer(
              'fx_dust',
              840,
              1500,
              move: PaintedMove.feet,
              scale: 1.2,
            ),
          ],
        ],
        flashes: const [(820, 940, 0.9)],
        hard: true,
        strokes: const [
          PaintedStroke(
            780,
            960,
            Offset(-2.2, -0.05),
            Offset(2.4, -0.05),
            0.2,
            core: Palette.strokeCore,
            edge: Color(0xFF73BED3),
            tail: 120,
          ),
        ],
      );
    case 'show_piercing_volley':
      // Piercing Volley (Aimed Shot + Multi Shot, 2.10.455): one volley, a
      // tight bundle of three arrows that streaks up from the hero's side,
      // strikes hard and goes on out the far side of the foe.
      return const PaintedPlan(
        1100,
        180,
        [
          PaintedLayer('vfx_arrow', 180, 460, f0: 0, f1: 4, scale: 1.4),
          PaintedLayer('fx_pierce', 160, 760, scale: 1.3, fadeFrom: 600),
          PaintedLayer(
            'fx_dust',
            240,
            900,
            dx: 1.0,
            dy: -0.25,
            scale: 0.55,
            fadeFrom: 700,
          ),
        ],
        strokes: [
          PaintedStroke(
            40,
            200,
            Offset(-1.7, 0.42),
            Offset(1.5, -0.32),
            0.05,
            core: Palette.strokeCore,
            edge: _volleyEdge,
            tail: 520,
            hold: true,
          ),
          PaintedStroke(
            60,
            220,
            Offset(-1.7, 0.55),
            Offset(1.6, -0.2),
            0.06,
            core: Palette.strokeCore,
            edge: _volleyEdge,
            tail: 520,
            hold: true,
          ),
          PaintedStroke(
            80,
            240,
            Offset(-1.7, 0.68),
            Offset(1.5, -0.08),
            0.05,
            core: Palette.strokeCore,
            edge: _volleyEdge,
            tail: 520,
            hold: true,
          ),
        ],
        flashes: [(180, 240, 0.6)],
        hard: true,
      );
    case 'show_stonefall_cry':
      // Stonefall Cry (Rallying Shout + Rockfall, 2.10.455): one shock wave.
      // The cry leaves the hero as a ring, and its front carries the stones
      // it tore loose; they strike the foe once, with the blow: the ground
      // erupts and the foe reels, stunned, all at that moment.
      return const PaintedPlan(
        1150,
        300,
        [
          PaintedLayer(
            'fx_aura_shout_rings',
            0,
            220,
            onSource: true,
            scale: 0.9,
            fadeFrom: 120,
          ),
          PaintedLayer('fx_wind', 40, 300, move: PaintedMove.comet, scale: 1.2),
          PaintedLayer(
            'fx_aura_stone_slabs_lit',
            40,
            300,
            move: PaintedMove.comet,
            f0: 0,
            f1: 1,
            scale: 1.0,
          ),
          PaintedLayer('fx_quake', 300, 900, scale: 1.15, fadeFrom: 720),
          PaintedLayer(
            'fx_aura_stone_ring_lit',
            300,
            820,
            f0: 6,
            f1: 9,
            scale: 1.3,
            fadeFrom: 640,
          ),
          PaintedLayer(
            'fx_dust',
            300,
            950,
            move: PaintedMove.feet,
            scale: 0.8,
            fadeFrom: 760,
          ),
          PaintedLayer(
            'vfx_stun',
            330,
            1150,
            dy: -0.62,
            scale: 1.2,
            fadeFrom: 950,
          ),
        ],
        flashes: [(300, 370, 0.55)],
        hard: true,
        crack: true,
      );
    case 'show_venom_cross':
      // The Tower's Venomous Ambush (the user, 23 December: no serpent; their
      // pick of two): Backstab's blade, two quick crossing cuts across the
      // foe, then the wound bursts into Poison where they cross, thick drops
      // thrown along both cuts and running down.
      return const PaintedPlan(
        1200,
        300,
        [
          PaintedLayer('fx_poison', 300, 960, scale: 1.05, fadeFrom: 720),
          PaintedLayer(
            'fx_poison',
            230,
            820,
            dx: -0.45,
            dy: -0.4,
            scale: 0.6,
            fadeFrom: 660,
          ),
          PaintedLayer(
            'fx_poison',
            340,
            900,
            dx: 0.45,
            dy: -0.4,
            scale: 0.6,
            fadeFrom: 720,
          ),
          PaintedLayer(
            'fx_poison',
            380,
            940,
            dx: -0.4,
            dy: 0.42,
            scale: 0.6,
            fadeFrom: 760,
          ),
          PaintedLayer(
            'fx_poison',
            260,
            860,
            dx: 0.4,
            dy: 0.42,
            scale: 0.6,
            fadeFrom: 700,
          ),
        ],
        strokes: [
          PaintedStroke(
            30,
            170,
            Offset(-0.8, -0.72),
            Offset(0.8, 0.72),
            0.15,
            core: Palette.strokeCore,
            edge: _venomEdge,
            tail: 480,
          ),
          PaintedStroke(
            150,
            300,
            Offset(0.8, -0.72),
            Offset(-0.8, 0.72),
            0.17,
            core: Palette.strokeCore,
            edge: _venomEdge,
            tail: 420,
          ),
        ],
        flashes: [(300, 360, 0.55)],
        hard: true,
      );
    case 'show_serpent':
      // The ground swells, the serpent's coil rises behind the foe and its
      // head strikes down at it, venom flying; then it sinks back.
      return const PaintedPlan(
        1700,
        760,
        [
          PaintedLayer(
            'fx_dust',
            0,
            500,
            move: PaintedMove.feet,
            dx: 0.35,
            scale: 0.9,
          ),
          PaintedLayer(
            'fx_serpent_body',
            100,
            1500,
            move: PaintedMove.feet,
            dx: 0.5,
            scale: 1.2,
            rise: 0.9,
            mirror: true,
            fadeFrom: 1250,
          ),
          PaintedLayer(
            'fx_serpent_head',
            420,
            1250,
            dx: 0.2,
            dy: -0.3,
            scale: 1.05,
            mirror: true,
            fadeFrom: 1000,
          ),
          PaintedLayer('fx_poison', 700, 1400, scale: 0.8),
        ],
        flashes: [(760, 840, 0.4)],
        hard: true,
      );
    case 'show_wolves':
      // Spirit wolves cross the stage from the hero and hit one foe each.
      return const PaintedPlan(
        1500,
        800,
        [
          PaintedLayer(
            'fx_spirit_wolves',
            0,
            800,
            move: PaintedMove.run,
            dy: -0.28,
            scale: 1.0,
          ),
          PaintedLayer(
            'fx_spirit_wolves',
            90,
            860,
            move: PaintedMove.run,
            dy: -0.04,
            scale: 0.95,
          ),
          PaintedLayer(
            'fx_spirit_wolves',
            180,
            920,
            move: PaintedMove.run,
            dy: 0.2,
            scale: 0.9,
          ),
          PaintedLayer('fx_slash', 800, 1300, scale: 1.1),
        ],
        flashes: [(800, 880, 0.5)],
      );
    case 'show_scythe':
      // A huge scythe of spirit light reaps the whole line in one sweep.
      return const PaintedPlan(
        1400,
        640,
        [PaintedLayer('fx_scythe_sweep', 150, 1000, scale: 2.8, fadeFrom: 800)],
        flashes: [(640, 760, 0.7)],
        hard: true,
      );
  }
  throw ArgumentError('no showpiece plan for $effect');
}

/// Draws the code scene of [plan] at [ms] over the target [at].
void paintShow(
  Canvas canvas,
  PaintedPlan plan,
  Size layer,
  Rect at,
  Rect? source,
  double s,
  double ms, {
  double fade = 1,
}) {
  final script = plan.script;
  if (script == null) return;
  final px = max(2.0, (s / 24).roundToDouble());
  double snap(double v) => (v / px).round() * px;
  Paint fill(Color c, double a) => Paint()
    ..isAntiAlias = false
    ..color = c.withValues(alpha: (a * fade).clamp(0.0, 1.0));
  Color tone(String element, int i) =>
      Color(0xFF000000 | (_ramps[element] ?? _ramps['Fire']!)[i]);
  final c = at.center;
  final ground = snap(c.dy + s * 0.55);
  final hero = source?.center ?? Offset(at.left - s * 1.6, c.dy);
  void dot(double x, double y, Color col, double a, [double k = 1]) => canvas
      .drawRect(Rect.fromLTWH(snap(x), snap(y), px * k, px * k), fill(col, a));
  Paint line(Color col, double w, double a) => fill(col, a)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w;

  switch (script) {
    case 'bash':
      // The shield leaves the arm, spinning edge-first, and slams flat into
      // the foe: a ring of force, spokes of dust, then it drops away.
      final fly = (ms / plan.impactMs).clamp(0.0, 1.0);
      final ease = fly * fly;
      final after = ms - plan.impactMs;
      final target = c + Offset(hero.dx < c.dx ? -s * 0.12 : s * 0.12, 0);
      final pos = Offset.lerp(hero + Offset(0, -s * 0.05), target, ease)!;
      final drop = after > 200 ? (after - 200) / 300 : 0.0;
      final alpha = after > 200 ? (1 - drop).clamp(0.0, 1.0) : 1.0;
      if (alpha > 0) {
        // Edge-on while it flies (it turns to face the foe as it lands), then
        // flat and large; the heater shape is a path on the pixel grid.
        final face = (0.25 + 0.75 * ease).clamp(0.0, 1.0);
        final grow = 0.8 + 0.5 * ease;
        final w = s * 0.62 * grow * face;
        final h = s * 0.74 * grow;
        final top = pos.dy - h / 2 + (after > 200 ? drop * s * 0.5 : 0);
        final left = pos.dx - w / 2;
        // A motion trail while it flies.
        if (fly < 1) {
          for (var i = 1; i <= 4; i++) {
            final back = Offset.lerp(hero, target, max(0, ease - i * 0.07))!;
            canvas.drawRect(
              Rect.fromCenter(
                center: back,
                width: w * (1 - i * 0.12),
                height: h * 0.8,
              ),
              fill(const Color(0xFFB8C4CC), 0.22 * (1 - i / 5)),
            );
          }
        }
        final body = Path()
          ..moveTo(left, top)
          ..lineTo(left + w, top)
          ..lineTo(left + w, top + h * 0.55)
          ..lineTo(left + w / 2, top + h)
          ..lineTo(left, top + h * 0.55)
          ..close();
        canvas.drawPath(body, fill(const Color(0xFF6E7F8D), alpha));
        final inner = Path()
          ..moveTo(left + px * 2, top + px * 2)
          ..lineTo(left + w - px * 2, top + px * 2)
          ..lineTo(left + w - px * 2, top + h * 0.53)
          ..lineTo(left + w / 2, top + h - px * 3)
          ..lineTo(left + px * 2, top + h * 0.53)
          ..close();
        canvas.drawPath(inner, fill(const Color(0xFF9BB0BE), alpha));
        // The light half, the boss and the cross on the face.
        canvas.drawRect(
          Rect.fromLTWH(left + px * 2, top + px * 2, w / 2 - px * 2, h * 0.5),
          fill(const Color(0xFFC3D2DC), alpha * 0.55),
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(left + w / 2, top + h * 0.38),
            width: max(px * 2, w * 0.16),
            height: h * 0.5,
          ),
          fill(const Color(0xFFA53030), alpha),
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(left + w / 2, top + h * 0.3),
            width: w * 0.55,
            height: max(px * 2, h * 0.12),
          ),
          fill(const Color(0xFFA53030), alpha),
        );
        canvas.drawCircle(
          Offset(left + w / 2, top + h * 0.38),
          px * 1.5,
          fill(const Color(0xFFE8D58A), alpha),
        );
        canvas.drawPath(body, line(const Color(0xFF2B3640), px, alpha));
      }
      if (after >= 0 && after <= 420) {
        final k = after / 420;
        final r = s * (0.25 + 0.95 * k);
        canvas.drawOval(
          Rect.fromCenter(center: target, width: r * 2, height: r * 1.5),
          line(Palette.white, px * 2 * (1 - k) + px, 0.9 * (1 - k)),
        );
        canvas.drawOval(
          Rect.fromCenter(center: target, width: r * 1.4, height: r * 1.05),
          line(const Color(0xFFE8D58A), px, 0.8 * (1 - k)),
        );
        for (var i = 0; i < 8; i++) {
          final a = i * pi / 4 + 0.2;
          final from = target + Offset(cos(a), sin(a) * 0.8) * (r * 0.6);
          final to = target + Offset(cos(a), sin(a) * 0.8) * (r * 1.15);
          canvas.drawLine(from, to, line(Palette.white, px, 0.9 * (1 - k)));
        }
      }
    case 'meteor':
      // Three streaks of fire cross the sky to the ground beside the foe.
      const lands = [Offset(-1.3, 0.55), Offset(1.3, 0.5), Offset(0.85, 0.55)];
      for (var i = 0; i < 3; i++) {
        final k = ((ms - i * 70) / 330).clamp(0.0, 1.0);
        if (k <= 0 || ms > 900) continue;
        final end = c + lands[i] * s;
        final start = end + Offset(-s * 1.1, -s * 3.2);
        final head = Offset.lerp(start, end, k)!;
        final tail = Offset.lerp(start, end, max(0, k - 0.3))!;
        final a = k >= 1 ? 0.0 : 1.0;
        canvas.drawLine(tail, head, line(tone('Fire', 1), px * 2, a));
        canvas.drawLine(tail, head, line(tone('Fire', 0), px, a));
        canvas.drawCircle(head, px * 2, fill(tone('Fire', 0), a));
      }
      // The crater ring and the embers after the big one lands.
      final k = (ms - plan.impactMs) / 600;
      if (k >= 0 && k <= 1) {
        final rx = s * (0.3 + 0.7 * k);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(c.dx, ground),
            width: rx * 2,
            height: rx * 0.5,
          ),
          line(tone('Fire', 2), px, 1 - k),
        );
        for (var i = 0; i < 6; i++) {
          dot(
            c.dx + (i - 2.5) * s * 0.18,
            ground - k * s * (0.5 + 0.08 * i),
            i.isEven ? tone('Fire', 1) : tone('Fire', 0),
            1 - k,
            2,
          );
        }
      }
    case 'shadow':
      // The caster turns to smoke, a trail runs to the foe, a dark clone forms.
      final puff = (ms / 450).clamp(0.0, 1.0);
      if (ms < 700) {
        for (var i = 0; i < 4; i++) {
          canvas.drawCircle(
            hero + Offset((i - 1.5) * s * 0.12, -s * 0.15 * puff - i * px),
            px * (3 + 2 * puff),
            fill(const Color(0xFF3C3E4C), (1 - ms / 700) * 0.8),
          );
        }
      }
      for (var i = 0; i < 7; i++) {
        final k = (ms - 250 - i * 55) / 500;
        if (k < 0 || k > 1) continue;
        final p = Offset.lerp(hero, c, (i + 1) / 8)!;
        canvas.drawCircle(
          p + Offset(0, -px * (1 + i % 3)),
          px * 2.5,
          fill(const Color(0xFF3C3E4C), 0.7 * (1 - k)),
        );
      }
      final cl =
          ((ms - 500) / 250).clamp(0.0, 1.0) *
          (ms > 1150 ? (1 - (ms - 1150) / 250).clamp(0.0, 1.0) : 1.0);
      if (cl > 0) {
        final x = c.dx + s * 1.0, y = c.dy;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y - s * 0.28),
            width: s * 0.2,
            height: s * 0.22,
          ),
          fill(const Color(0xFF14161F), cl),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, y + s * 0.08),
              width: s * 0.34,
              height: s * 0.5,
            ),
            Radius.circular(px * 2),
          ),
          fill(const Color(0xFF14161F), cl),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, y + s * 0.08),
              width: s * 0.34,
              height: s * 0.5,
            ),
            Radius.circular(px * 2),
          ),
          line(tone('Fire', 1), px, cl * 0.9),
        );
      }
    case 'tempest':
      // A boiling wave sweeps across, then steam rises from the scalded foe.
      final k = ((ms - 150) / 650).clamp(0.0, 1.0);
      if (ms > 150 && ms < 1150) {
        final a = ms < 900 ? 1.0 : (1 - (ms - 900) / 250).clamp(0.0, 1.0);
        final front = ui.lerpDouble(at.left - s * 1.6, at.right + s * 0.4, k)!;
        final back = front - s * 1.7;
        final top = ground - s * 0.95;
        final path = Path()..moveTo(back, ground);
        for (var x = back; x <= front; x += px * 3) {
          path.lineTo(
            x,
            top + sin(x / (s * 0.12)) * px * 2 + (front - x) * 0.06,
          );
        }
        path.lineTo(front, ground);
        path.close();
        canvas.drawPath(path, fill(tone('Water', 2), 0.92 * a));
        for (var x = back + px * 4; x < front; x += px * 7) {
          dot(
            x,
            top - px * 2 + sin(x / (s * 0.12)) * px * 2,
            tone('Water', 0),
            a,
            2,
          );
        }
      }
      final scald =
          ((ms - 800) / 400).clamp(0.0, 1.0) *
          (ms > 1400 ? (1 - (ms - 1400) / 300).clamp(0.0, 1.0) : 1.0);
      if (scald > 0) {
        canvas.drawRect(
          Rect.fromCenter(center: c, width: s * 0.8, height: s * 1.1),
          fill(Palette.pixelEmber, 0.3 * scald),
        );
      }
      for (var i = 0; i < 5; i++) {
        final kk = (ms - 800 - i * 90) / 800;
        if (kk < 0 || kk > 1) continue;
        canvas.drawCircle(
          Offset(c.dx + (i - 2) * s * 0.18, c.dy - s * 0.2 - kk * s * 0.8),
          px * (3 + 2 * kk),
          fill(const Color(0xFFE0E4E8), 0.7 * (1 - kk)),
        );
      }
    case 'volley_a':
    case 'volley_b':
      // Arrows rain in a curve over the foe; one pins it.
      final shift = script == 'volley_b' ? 0.09 : 0.0;
      for (var i = 0; i < 9; i++) {
        final off = ((i * 0.27 + shift) % 2.4) - 1.2;
        final at0 = i * 38.0;
        final k = ((ms - at0) / 230).clamp(0.0, 1.0);
        if (ms < at0) continue;
        final endX = c.dx + off * s;
        final endY = ground - ((i * 7) % 5) * px;
        final startX = endX - s * 0.5;
        final startY = c.dy - s * 3.0;
        final p = Offset(
          ui.lerpDouble(startX, endX, k)!,
          ui.lerpDouble(startY, endY, k)!,
        );
        final tailP = p - Offset(-s * 0.06, s * 0.22);
        final stuck = k >= 1;
        final a = stuck
            ? (ms < plan.ms - 200 ? 1.0 : (plan.ms - ms) / 200).clamp(0.0, 1.0)
            : 1.0;
        canvas.drawLine(
          stuck ? Offset(endX, endY - s * 0.3) : tailP,
          stuck ? Offset(endX, endY) : p,
          line(tone('Wind', 0), px, a),
        );
        dot(endX - px, endY - s * 0.3 - px, tone('Wind', 2), a, 2);
      }
    case 'volley_big':
      // The giant arrow falls dead centre and stands in the ground.
      final k = (ms / 560).clamp(0.0, 1.0);
      final len = s * 1.6;
      final tip = ui.lerpDouble(c.dy - s * 3.4, ground, k * k)!;
      final a = ms < 900 ? 1.0 : (1 - (ms - 900) / 300).clamp(0.0, 1.0);
      canvas.drawLine(
        Offset(c.dx, tip - len),
        Offset(c.dx, tip),
        line(tone('Wind', 0), px * 4, a),
      );
      canvas.drawLine(
        Offset(c.dx, tip - len),
        Offset(c.dx, tip),
        line(tone('Wind', 2), px, a),
      );
      final head = Path()
        ..moveTo(c.dx, tip + px * 3)
        ..lineTo(c.dx - px * 4, tip - px * 3)
        ..lineTo(c.dx + px * 4, tip - px * 3)
        ..close();
      canvas.drawPath(head, fill(tone('Wind', 0), a));
      dot(c.dx - px * 3, tip - len, tone('Wind', 1), a, 2);
      dot(c.dx + px, tip - len + px * 3, tone('Wind', 1), a, 2);
      if (ms > 560 && ms < 900) {
        for (var i = 0; i < 4; i++) {
          dot(
            c.dx + (i - 1.5) * s * 0.2,
            ground - (ms - 560) * 0.05,
            tone('Wind', 1),
            1 - (ms - 560) / 340,
            2,
          );
        }
      }
    case 'drain':
      // A dark tendril runs from the foe to the hero, motes flowing along it.
      final grow = ((ms - 100) / 400).clamp(0.0, 1.0);
      final out = ms < 1100 ? 1.0 : (1 - (ms - 1100) / 400).clamp(0.0, 1.0);
      if (grow > 0 && out > 0) {
        final path = Path()..moveTo(c.dx, c.dy);
        const n = 8;
        for (var i = 1; i <= n; i++) {
          final t = i / n * grow;
          final p = Offset.lerp(c, hero, t)!;
          path.lineTo(
            snap(p.dx),
            snap(p.dy + sin(t * 9 + ms / 120) * s * 0.12),
          );
        }
        canvas.drawPath(path, line(tone('Void', 2), px * 3, 0.9 * out));
        canvas.drawPath(path, line(tone('Void', 1), px, out));
        for (var i = 0; i < 5; i++) {
          final k = ((ms / 600) + i / 5) % 1.0;
          final p = Offset.lerp(c, hero, k * grow)!;
          dot(
            p.dx,
            p.dy + sin(k * 9 + ms / 120) * s * 0.12 - px,
            tone('Void', 0),
            out,
            2,
          );
        }
      }
      final haze =
          ((ms - 300) / 400).clamp(0.0, 1.0) *
          (ms > 1200 ? (1 - (ms - 1200) / 300).clamp(0.0, 1.0) : 1.0);
      if (haze > 0) {
        canvas.drawRect(
          Rect.fromCenter(center: c, width: s * 0.8, height: s * 1.1),
          fill(Palette.pixelSlate, 0.4 * haze),
        );
        canvas.drawOval(
          Rect.fromCenter(center: hero, width: s * 0.9, height: s * 1.2),
          fill(tone('Void', 1), 0.28 * haze),
        );
      }
    case 'shatter':
      // The ice block stands round the foe until the big sword lands (the
      // fourth burst, 4 gaps and a fall in), then bursts into shards.
      const landAt = 4 * 80.0 + 340;
      if (ms < landAt) {
        final r = Rect.fromCenter(
          center: c + Offset(0, s * 0.05),
          width: s * 0.78,
          height: s * 1.12,
        );
        final a = ms < 120 ? ms / 120 : 1.0;
        canvas.drawRect(r, fill(tone('Ice', 1), 0.32 * a));
        canvas.drawRect(r, line(tone('Ice', 0), px, 0.9 * a));
        canvas.drawLine(
          r.topLeft + Offset(px * 2, px * 2),
          r.topLeft + Offset(px * 8, px * 8),
          line(tone('Ice', 0), px, a),
        );
      } else {
        final k = (ms - landAt) / 520;
        if (k >= 0 && k <= 1) {
          for (var i = 0; i < 9; i++) {
            final ang = (i / 9) * 2 * pi + 0.3;
            final r = s * (0.15 + 0.6 * k);
            final o =
                c + Offset(cos(ang) * r, sin(ang) * r * 0.9 + s * 0.5 * k * k);
            final side = Offset(-sin(ang), cos(ang)) * px;
            final tip = o + Offset(cos(ang) * px * 3, sin(ang) * px * 3);
            final shard = Path()
              ..moveTo(tip.dx, tip.dy)
              ..lineTo(o.dx + side.dx, o.dy + side.dy)
              ..lineTo(o.dx - side.dx, o.dy - side.dy)
              ..close();
            canvas.drawPath(
              shard,
              fill(i.isEven ? tone('Ice', 0) : tone('Ice', 1), 1 - k),
            );
          }
        }
      }
    case 'stone_lock':
      // The stance locks: Art's slabs sink and scatter, so the shell closing
      // round the hero is drawn here, a ring of plates and a lintel, glowing
      // a moment at its edge, then settling.
      final k = ((ms - 450) / 450).clamp(0.0, 1.0);
      if (k > 0) {
        final out = ms < 1250 ? 1.0 : (1 - (ms - 1250) / 250).clamp(0.0, 1.0);
        const rim = [0xFFA8B5B2, 0xFF819796, 0xFF577277, 0xFF394A50];
        final hc = (source ?? at).center;
        final bottom = (source ?? at).bottom;
        for (final (dx, h) in [
          (-0.46, 0.9),
          (-0.26, 1.1),
          (0.26, 1.1),
          (0.46, 0.9),
        ]) {
          final top = bottom - s * 0.6 * h * k;
          final r = Rect.fromLTRB(
            hc.dx + dx * s - px * 3,
            top,
            hc.dx + dx * s + px * 3,
            bottom,
          );
          canvas.drawRect(r, fill(Color(rim[2]), out));
          canvas.drawRect(r, line(Color(rim[3]), px, out));
          canvas.drawRect(
            Rect.fromLTWH(r.left + px, top + px, px * 2, px * 2),
            fill(Color(rim[0]), out),
          );
        }
        if (k >= 1) {
          final lintel = Rect.fromLTRB(
            hc.dx - s * 0.52,
            bottom - s * 0.7,
            hc.dx + s * 0.52,
            bottom - s * 0.7 + px * 3,
          );
          canvas.drawRect(lintel, fill(Color(rim[2]), out));
          canvas.drawRect(lintel, line(Color(rim[3]), px, out));
          final glow = sin(pi * ((ms - 900) / 400).clamp(0.0, 1.0));
          canvas.drawOval(
            Rect.fromCenter(
              center: hc + Offset(0, s * 0.05),
              width: s * 1.1,
              height: s * 1.35,
            ),
            line(Color(rim[0]), px, 0.5 * glow * out),
          );
        }
      }
    case 'berserk':
      // The edge of the screen pulses red, a red glow on the hero, and the
      // heavy blow leaves a red afterimage.
      final pulse = sin(pi * (ms / 900).clamp(0.0, 1.0));
      if (pulse > 0 && layer.width > 0) {
        for (var i = 0; i < 6; i++) {
          canvas.drawRect(
            Rect.fromLTWH(
              i * px,
              i * px,
              layer.width - i * px * 2,
              layer.height - i * px * 2,
            ),
            line(const Color(0xFFA53030), px, 0.5 * pulse * (1 - i / 6)),
          );
        }
      }
      if (ms < 800) {
        canvas.drawOval(
          Rect.fromCenter(center: hero, width: s * 0.9, height: s * 1.25),
          fill(
            const Color(0xFFA53030),
            0.3 * sin(pi * (ms / 800).clamp(0.0, 1.0)),
          ),
        );
      }
      paintStrokes(
        canvas,
        plan,
        c + Offset(-s * 0.14, 0),
        s,
        ms - 130,
        fade: 0.35 * fade,
      );
  }
}

/// The poison-green edge of the Tower's venom cut.
const Color _venomEdge = Palette.green53;

/// The wind-green edge of Piercing Volley's arrows.
const Color _volleyEdge = Palette.apolloLeaf;
