// QA guard for the user's request of 6 December 2026: "remove the lines code
// generated triggered on almost every skill", made precise by the user the
// same day: "The only ones I wanted to remove from now are the lines on the
// attack, like slashes during combat." Done by UX in v2.10.229 (#1490): the
// slash strokes of a blow and the rays of the poison fist are gone from the
// Tower's panel effects (fight_panel_fx.dart).
//
// UX's own test (ux_skill_no_lines_test.dart) reads the source of that one
// file for three words (`drawLine(`, `_line(`, `void slash(`). This guard
// looks at what is drawn instead: it plays the effects and records every
// call their painters make on the canvas.
//
// A fight draws a skill's effect on two layers, both watched here:
// - the Tower's panel effects (PanelFxLayer, painter `_FxPainter`): a blow,
//   a Fire hit, the poison fist, a poison tick, the lingering drips. The
//   fight picks one from its own hit events (fight_effects.dart, _onFxHit).
//   No line at all may be drawn there;
// - the effect layer of every fight, story and Tower (CombatVfxLayer,
//   painter `_VfxPainter`): Art's pixel strips, the floating number and, for
//   a clan card, its accent. The attack itself (the style: Art's strip) may
//   draw no line. A CLAN CARD'S ACCENT STAYS, BY THE USER'S DECISION: the
//   sparks and ring of a fusion, the chevrons of an ascension, the sigil's
//   rings of a sub-clan's skill, the rune fragments of a secret (vfx_fx.dart,
//   `_Fx._accent`) are lines drawn by code and are allowed. They are told
//   apart by where the call is made: a canvas call whose stack passes
//   through `_Fx._accent` is the accent's and is never judged; every other
//   call is the attack's.
//
// What counts as a generated line: drawLine, drawPoints as lines or as a
// polygon, and any stroke that is not a plain rectangle (a stroked path, arc,
// circle, oval or rounded rectangle).
// What may be drawn:
// - a stroked drawRect: the panel's own frame flashing on a hit and the
//   1 px border of a poisoned panel (they stay: v2.10.229's changelog);
// - filled rectangles: the bar's chunk, the embers, the drips, the bar's
//   2 px underline, the crit flash, the vignette, a mighty blow's flash;
// - images (Art's strips), text (the numbers), and the canvas moves;
// - anything a clan card's accent draws.
// A call this guard does not know fails it, so a new way to draw cannot
// slip by. A filled rectangle is never judged by its shape (the bar's
// underline stays), so a line faked with one is not seen here.
//
// The vector effects drawn by code (vfx_blocks.dart, vfx_tiers.dart: the
// slash, the claw marks, the thrust...) are switched off since v2.10.192
// (`vfxVectorFallback`); the guard checks they stay off and never judges
// what they draw. QA_SKILL_LINES_INFO=1 runs one case alone that lists which
// skills would draw a line with the switch on.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight/fight_panel_fx.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/combat_vfx.dart';
import 'package:narrative_data_app/widgets/pixel_sprite.dart';
import 'package:narrative_data_app/widgets/pixel_vfx.dart';

import 'skill_fight_harness.dart' as story;
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_foes_turn.dart';
import 'support/todays_fight_page.dart';

/// QA_SKILL_LINES_INFO=1: only the listing of what the switched-off vector
/// effects would draw is run (it must find the strips not loaded yet).
final _info = Platform.environment['QA_SKILL_LINES_INFO'] == '1';

// ------------------------------------------------------------ the recording

/// What one canvas call is, for this guard.
enum _Draw {
  /// A generated line: drawLine, drawPoints as lines, any stroke that is not
  /// a plain rectangle.
  line,

  /// A filled shape drawn by code (a circle, a path, an oval): no line, but
  /// a vector effect.
  shape,

  /// A stroked rectangle: a panel's frame.
  frame,

  /// A filled rectangle.
  fill,
  image,
  text,

  /// save, translate, rotate, clip...
  move,

  /// A call the guard has no rule for.
  unknown,
}

final _symbolName = RegExp(r'Symbol\("([^"]+)"\)');

String _nameOf(Symbol member) =>
    _symbolName.firstMatch('$member')?.group(1) ?? '$member';

_Draw _classOf(String name, List<dynamic> args) {
  final paint = args.whereType<Paint>().lastOrNull;
  final stroked = paint?.style == PaintingStyle.stroke;
  switch (name) {
    case 'drawLine':
      return _Draw.line;
    case 'drawPoints' || 'drawRawPoints':
      return args.first == ui.PointMode.points ? _Draw.shape : _Draw.line;
    case 'drawPath' ||
        'drawArc' ||
        'drawCircle' ||
        'drawOval' ||
        'drawRRect' ||
        'drawDRRect':
      return stroked ? _Draw.line : _Draw.shape;
    case 'drawVertices' || 'drawShadow':
      return _Draw.shape;
    case 'drawRect':
      return stroked ? _Draw.frame : _Draw.fill;
    case 'drawColor' || 'drawPaint':
      return _Draw.fill;
    case 'drawImage' ||
        'drawImageRect' ||
        'drawImageNine' ||
        'drawAtlas' ||
        'drawRawAtlas' ||
        'drawPicture':
      return _Draw.image;
    case 'drawParagraph':
      return _Draw.text;
    case 'save' ||
        'restore' ||
        'saveLayer' ||
        'restoreToCount' ||
        'translate' ||
        'rotate' ||
        'scale' ||
        'skew' ||
        'transform' ||
        'clipRect' ||
        'clipRRect' ||
        'clipPath':
      return _Draw.move;
  }
  return _Draw.unknown;
}

/// A call as a failure names it: "drawLine, stroked".
String _callOf(String name, List<dynamic> args) {
  final paint = args.whereType<Paint>().lastOrNull;
  final mode = args.whereType<ui.PointMode>().firstOrNull;
  return '$name${mode == null ? '' : ' as ${mode.name}'}'
      '${paint?.style == PaintingStyle.stroke ? ', stroked' : ''}';
}

/// A canvas that draws nothing and counts what it is asked to draw.
class _Rec implements Canvas {
  final Map<_Draw, int> count = {for (final d in _Draw.values) d: 0};

  /// The first call of each kind, as [_callOf] names it.
  final Map<_Draw, String> first = {};
  int _saves = 0;

  int of(_Draw d) => count[d]!;

  /// Everything drawn (the moves are not).
  int get drawn => _Draw.values
      .where((d) => d != _Draw.move)
      .fold(0, (sum, d) => sum + count[d]!);

  void _note(String name, List<dynamic> args) {
    final d = _classOf(name, args);
    count[d] = count[d]! + 1;
    first.putIfAbsent(d, () => _callOf(name, args));
  }

  @override
  int getSaveCount() => _saves;

  @override
  void save() {
    _saves++;
    _note('save', const []);
  }

  @override
  void restore() {
    _saves--;
    _note('restore', const []);
  }

  @override
  void noSuchMethod(Invocation invocation) =>
      _note(_nameOf(invocation.memberName), invocation.positionalArguments);
}

_Rec _paint(CustomPainter painter, Size size) {
  final rec = _Rec();
  painter.paint(rec, size);
  return rec;
}

/// Where in lib/ a canvas call was made, from its stack: the function and
/// its file and line, then its callers.
String _framesOf(StackTrace stack) {
  final frames = RegExp(
    r'#\d+\s+(.+?) \(package:narrative_data_app/'
    r'(\S+?\.dart):(\d+)',
  ).allMatches('$stack').take(3).map((m) => '${m[1]} (lib/${m[2]}:${m[3]})');
  return frames.isEmpty ? 'outside lib/' : frames.join(' < ');
}

/// Where in lib/ the first call of kind [wanted] is made as [painter] paints.
String _whereOf(CustomPainter painter, Size size, _Draw wanted) {
  final rec = TestRecordingCanvas();
  painter.paint(rec, size);
  for (final r in rec.invocations) {
    final i = r.invocation;
    if (_classOf(_nameOf(i.memberName), i.positionalArguments) != wanted) {
      continue;
    }
    return _framesOf(r.stack);
  }
  return 'not drawn a second time';
}

/// What the effect layer of every fight (`_VfxPainter`) draws at one
/// instant, the clan card's accent set apart from the attack: a call made
/// under `_Fx._accent` (its stack says so) is the accent's.
class _LayerLook {
  int images = 0, texts = 0, drawn = 0;

  /// The lines and shapes of the accent (allowed), and its lines alone.
  int accent = 0, accentLines = 0;

  /// The first generated line that is not the accent's: the call, and where.
  String? line, lineAt;

  /// The first call the guard has no rule for.
  String? strange, strangeAt;
}

final _accentFrame = RegExp(r'\b_Fx\._accent\b');

_LayerLook _lookAtLayer(CustomPainter painter, Size size) {
  final look = _LayerLook();
  final rec = TestRecordingCanvas();
  painter.paint(rec, size);
  for (final r in rec.invocations) {
    final name = _nameOf(r.invocation.memberName);
    final args = r.invocation.positionalArguments;
    final d = _classOf(name, args);
    if (d == _Draw.move) continue;
    look.drawn++;
    switch (d) {
      case _Draw.image:
        look.images++;
      case _Draw.text:
        look.texts++;
      case _Draw.line || _Draw.shape:
        if (_accentFrame.hasMatch('${r.stack}')) {
          look.accent++;
          if (d == _Draw.line) look.accentLines++;
        } else if (d == _Draw.line && look.line == null) {
          look.line = _callOf(name, args);
          look.lineAt = _framesOf(r.stack);
        }
      case _Draw.unknown:
        look.strange ??= _callOf(name, args);
        look.strangeAt ??= _framesOf(r.stack);
      case _Draw.frame || _Draw.fill || _Draw.move:
        break;
    }
  }
  return look;
}

/// The painters of a fight's effect layer of type [layer] now on screen.
List<(CustomPainter, Size)> _paintersOf(Type layer) => [
  for (final e
      in find
          .descendant(
            of: find.byType(layer),
            matching: find.byType(CustomPaint),
          )
          .evaluate())
    if ((e.widget as CustomPaint).painter case final CustomPainter p)
      (p, (e.renderObject! as RenderBox).size),
];

/// What the guard found, grouped by what was drawn and where.
class _Findings {
  final Map<String, List<String>> _groups = {};

  bool get isEmpty => _groups.isEmpty;

  /// [who] (a skill and its effect kind) made [painter] draw [call] at
  /// [where].
  void add(String who, CustomPainter painter, String call, String where) {
    final group = _groups.putIfAbsent(
      'painter ${painter.runtimeType}: $call, drawn at $where',
      () => [],
    );
    if (!group.contains(who)) group.add(who);
  }

  /// One finding of [rec]'s call of kind [d], if it made one.
  void take(_Rec rec, _Draw d, String who, CustomPainter painter, Size size) {
    if (rec.of(d) == 0) return;
    add(who, painter, rec.first[d]!, _whereOf(painter, size, d));
  }

  @override
  String toString() => [
    for (final g in _groups.entries)
      '- ${g.key}\n  ${g.value.length} case(s): '
          '${g.value.take(12).join('; ')}'
          '${g.value.length > 12 ? '; ...' : ''}',
  ].join('\n');
}

// ----------------------------------------------------------------- the data

Map<String, dynamic> _table(String name) =>
    jsonDecode(File('assets/gamedata/$name.json').readAsStringSync())
        as Map<String, dynamic>;

final Map<String, dynamic> _skills = _table('skills');
final Map<String, dynamic> _spells = _table('spells');

Map<String, dynamic> _skill(String id) => _skills[id] as Map<String, dynamic>;

String _elementOf(Map<String, dynamic> row) =>
    row['element']?.toString() ?? 'None';

/// Every strip and every tint the fights of this file may ask for, loaded
/// before anything is played: a strip asked for inside a test's fake time is
/// never asked for again, and the effect would then draw nothing.
bool _stripsLoaded = false;

Future<void> _loadStrips(WidgetTester tester) async {
  if (_stripsLoaded) return;
  final palettes = <String, (VfxStyle, VfxPalette)>{};
  for (final style in VfxStyle.values) {
    for (final element in vfxElementNames) {
      final p = paletteFor(style, element);
      palettes['${style.name}:${p.primary}:${p.secondary}'] = (style, p);
    }
  }
  bool ready() => palettes.values.every(
    (sp) =>
        pixelAssetsFor(sp.$1)
            .every((asset) => PixelVfxTints.of(asset, sp.$2) != null),
  );
  await tester.runAsync(() async {
    PixelStrips.preload(allPixelVfxAssets);
    for (var i = 0; i < 400 && !PixelStrips.ready(allPixelVfxAssets); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    for (var i = 0; i < 600 && !ready(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  });
  expect(
    PixelStrips.ready(allPixelVfxAssets) && ready(),
    isTrue,
    reason:
        'Art\'s strips or their tints did not load: the effects would '
        'draw nothing and the guard would check nothing',
  );
  _stripsLoaded = true;
}

// --------------------------------------- the effect layer of every fight

/// One effect as a fight plays it on its effect layer (CombatVfxController
/// .play): [who] is the skill, [fx] its kind (the style, the accent, the
/// tier).
class _Burst {
  _Burst(
    this.who,
    this.style, {
    this.onHero = false,
    this.element = 'None',
    this.text,
    this.textKind = VfxTextKind.info,
    this.power = 1.0,
    this.accent = VfxAccent.none,
  });

  final String who;
  final VfxStyle style;
  final bool onHero;
  final String element;
  final String? text;
  final VfxTextKind textKind;
  final double power;
  final VfxAccent accent;

  String get fx =>
      '${style.name}'
      '${accent == VfxAccent.none ? '' : ' + ${accent.name} accent'}, '
      '${vfxTierFor(power).name}';

  /// The burst the layer will make of it, for its length.
  int get lifeMs => VfxBurst(
    style: style,
    palette: paletteFor(style, element),
    target: GlobalKey(),
    text: text,
    power: power,
    seed: 1,
  ).lifeMs;
}

/// The effects a skill plays on the effect layer, as the fight asks for them
/// (fight_effects.dart): the hero's Skill face on a foe (_playFaceEffects: a
/// plain hit and a critical one that takes much of the foe's health, each
/// with the clan card's accent), its heal on the hero when it heals, and the
/// same skill as a foe's move on the hero (_playEnemyMoveEffects, a boss's).
List<_Burst> _burstsOfSkill(String id) {
  final skill = _skill(id);
  final element = _elementOf(skill);
  final rarity = skill['rarity']?.toString().toLowerCase();
  final support = isSupportSkill(skill);
  final style = styleForFace('Skill', skill);
  final accent = vfxAccentOf(skill);
  final heal = (skill['healAmount'] as num?)?.toInt() ?? 0;
  return [
    _Burst(
      '$id (the hero\'s face)',
      support ? VfxStyle.slash : style,
      element: element,
      text: '-12',
      textKind: VfxTextKind.damage,
      power: vfxPowerFor(rarity: rarity, amount: 12, targetMaxHealth: 100),
      accent: accent,
    ),
    _Burst(
      '$id (the hero\'s face, a critical)',
      support ? VfxStyle.slash : style,
      element: element,
      text: '-40',
      textKind: VfxTextKind.crit,
      power: vfxPowerFor(
        rarity: rarity,
        tier: 2,
        amount: 40,
        targetMaxHealth: 100,
        critical: true,
      ),
      accent: accent,
    ),
    if (heal > 0)
      _Burst(
        '$id (its heal on the hero)',
        support ? style : VfxStyle.heal,
        onHero: true,
        element: support ? element : 'None',
        text: '+$heal',
        textKind: VfxTextKind.heal,
        power: vfxPowerFor(rarity: rarity, amount: heal, targetMaxHealth: 100),
        accent: accent,
      ),
    _Burst(
      '$id (a foe\'s move)',
      styleForEnemyMove(id, _skills),
      onHero: true,
      element: element,
      text: '-9',
      textKind: VfxTextKind.hurt,
      power: vfxPowerFor(
        rarity: skill['rarity']?.toString(),
        amount: 9,
        targetMaxHealth: 60,
        boss: true,
      ),
    ),
  ];
}

/// A spell's effect (fight_actions.dart): on a foe for a Damage or a Status
/// spell, on the hero otherwise.
_Burst _burstOfSpell(String id) {
  final spell = _spells[id] as Map<String, dynamic>;
  final effect = spell['effect']?.toString() ?? 'Damage';
  final onFoe = spell['target']?.toString() == 'Enemy';
  final damage = effect == 'Damage';
  final mana = (spell['manaCost'] as num?)?.toInt() ?? 0;
  return _Burst(
    '$id (a spell)',
    styleForSpell(
      vfx: spell['vfx']?.toString(),
      element: _elementOf(spell),
      effect: effect.toLowerCase(),
    ),
    onHero: !onFoe,
    element: _elementOf(spell),
    text: damage ? '-20' : null,
    textKind: damage ? VfxTextKind.damage : VfxTextKind.info,
    power: damage
        ? vfxPowerFor(manaCost: mana, amount: 20, targetMaxHealth: 60)
        : vfxPowerFor(manaCost: mana),
  );
}

/// What one burst drew over its whole life.
class _Played {
  _Played(this.burst);
  final _Burst burst;
  int images = 0, texts = 0;

  /// What its clan card's accent drew (lines and shapes), and its lines.
  int accent = 0, accentLines = 0;

  /// The attack itself (not the accent) drew a generated line.
  bool lined = false;
}

/// What a run of bursts drew: the generated lines of the attacks (a clan
/// card's accent is not judged).
class _LayerRun {
  final played = <_Played>[];
  final lines = _Findings();
  final unknown = _Findings();
}

/// Plays [bursts] one at a time on a real CombatVfxLayer, 40 ms at a time for
/// its whole life, and records what its painter draws at each step.
Future<_LayerRun> _playBursts(WidgetTester tester, List<_Burst> bursts) async {
  final run = _LayerRun();
  final controller = CombatVfxController();
  addTearDown(controller.dispose);
  final foe = GlobalKey(), hero = GlobalKey();
  usePhone(tester, const Size(412, 860));
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Positioned(
            left: 250,
            top: 150,
            width: 96,
            height: 96,
            child: SizedBox(key: foe),
          ),
          Positioned(
            left: 40,
            top: 560,
            width: 96,
            height: 96,
            child: SizedBox(key: hero),
          ),
          Positioned.fill(child: CombatVfxLayer(controller: controller)),
        ],
      ),
    ),
  );
  final (painter, size) = _paintersOf(CombatVfxLayer).single;
  const step = 40;
  for (final b in bursts) {
    final p = _Played(b);
    run.played.add(p);
    controller.play(
      style: b.style,
      target: b.onHero ? hero : foe,
      source: b.onHero ? foe : hero,
      element: b.element,
      text: b.text,
      textKind: b.textKind,
      power: b.power,
      accent: b.accent,
    );
    await tester.pump();
    // Its life, and a mighty blow's pause.
    final who = '${b.who} [${b.fx}]';
    var strange = false;
    for (var ms = 0; ms <= b.lifeMs + 200; ms += step) {
      final look = _lookAtLayer(painter, size);
      p.images += look.images;
      p.texts += look.texts;
      p.accent += look.accent;
      p.accentLines += look.accentLines;
      if (!p.lined && look.line != null) {
        p.lined = true;
        run.lines.add(who, painter, look.line!, look.lineAt!);
      }
      if (!strange && look.strange != null) {
        strange = true;
        run.unknown.add(who, painter, look.strange!, look.strangeAt!);
      }
      await tester.pump(const Duration(milliseconds: step));
    }
    // The layer is empty again: the next burst is read alone.
    for (var i = 0; i < 20 && _paint(painter, size).drawn > 0; i++) {
      await tester.pump(const Duration(milliseconds: step));
    }
    expect(
      _paint(painter, size).drawn,
      0,
      reason: '$who is still drawing 0.8 s after its end',
    );
  }
  await tester.pumpWidget(const SizedBox());
  return run;
}

/// Every skill and every spell on the effect layer, played once for the
/// cases that judge it.
_LayerRun? _everySkillRun;

Future<_LayerRun> _everySkill(WidgetTester tester) async {
  await _loadStrips(tester);
  return _everySkillRun ??= await _playBursts(tester, [
    for (final id in _skills.keys) ..._burstsOfSkill(id),
    for (final id in _spells.keys) _burstOfSpell(id),
    ..._plainAttacks,
  ]);
}

/// A plain Attack face with each weapon in hand and with none, a plain hit
/// and a critical, and a foe's plain attack (fight_effects.dart).
List<_Burst> get _plainAttacks => [
  for (final weapon in <WeaponFamily?>[null, ...WeaponFamily.values])
    for (final critical in const [false, true])
      _Burst(
        'a plain Attack face (${weapon?.name ?? 'no weapon row'})'
        '${critical ? ', a critical' : ''}',
        styleForFace('Attack', null, weapon: weapon),
        text: critical ? '-30' : '-8',
        textKind: critical ? VfxTextKind.crit : VfxTextKind.damage,
        power: vfxPowerFor(
          rarity: 'common',
          amount: critical ? 30 : 8,
          targetMaxHealth: 100,
          critical: critical,
        ),
      ),
  _Burst(
    'a foe\'s plain attack',
    styleForEnemyMove('', _skills),
    onHero: true,
    element: 'Enemy',
    text: '-6',
    textKind: VfxTextKind.hurt,
    power: vfxPowerFor(amount: 6, targetMaxHealth: 60),
  ),
];

/// The effect really played: every burst drew its strip, and its number when
/// it has one.
void _expectSeen(_LayerRun run) {
  expect(
    run.unknown.isEmpty,
    isTrue,
    reason:
        'the effect layer makes a canvas call this guard has no rule '
        'for (add it to _classOf):\n${run.unknown}',
  );
  final blind = [
    for (final p in run.played)
      if (p.images == 0 || (p.burst.text != null && p.texts == 0))
        '${p.burst.who} [${p.burst.fx}]: ${p.images} strip frame(s), '
            '${p.texts} number(s)',
  ];
  expect(
    blind,
    isEmpty,
    reason:
        'these effects drew no strip or no number: the recording does '
        'not see them and would check nothing',
  );
}

// ------------------------------------------------- the Tower's panel effects

/// The method of `_FxPainter` that draws a play: every kind the fight can
/// start. A new kind stops this file from compiling until it is given a
/// name here, and so is played below.
String _panelFxOf(PanelFxPlay p) => switch (p.kind) {
  PanelFxKind.tick => 'poison tick',
  PanelFxKind.hit => switch (p.skill) {
    PanelFxSkill.basic => 'basic',
    PanelFxSkill.fire => 'fire',
    PanelFxSkill.poison => 'poison fist',
  },
};

const _foe0 = FightTarget(FightSide.foe, 0, 'enemy_0');
const _foe1 = FightTarget(FightSide.foe, 1, 'enemy_1');
const _heroTarget = FightTarget(FightSide.party, 0, 'player');

/// Plays every instant (20 ms apart) of the panel plays [painter] holds and
/// returns what was drawn, the generated lines going to [lines].
({int frames, int drawn}) _sweepPanel(
  CustomPainter painter,
  Size size,
  double from,
  double length,
  String who,
  _Findings lines,
  _Findings unknown, {
  double step = 20,
}) {
  var frames = 0, drawn = 0;
  var lined = false, strange = false;
  for (var ms = 0.0; ms <= length; ms += step) {
    panelFx.frozenMs = from + ms;
    final rec = _paint(painter, size);
    drawn += rec.drawn;
    frames += rec.of(_Draw.frame);
    if (!lined && rec.of(_Draw.line) > 0) {
      lined = true;
      lines.add(
        '$who, at ${ms.round()} ms',
        painter,
        rec.first[_Draw.line]!,
        _whereOf(painter, size, _Draw.line),
      );
    }
    if (!strange && rec.of(_Draw.unknown) > 0) {
      strange = true;
      unknown.take(rec, _Draw.unknown, who, painter, size);
    }
  }
  return (frames: frames, drawn: drawn);
}

// ---------------------------------------------------------- the real fights

/// Watches the effect layers of a real fight on screen: at each look every
/// painter of the two layers is painted again on the recording canvas as it
/// stands, and each panel play met is played through from its first instant
/// to its last.
class _FightWatch {
  final lines = _Findings();
  final unknown = _Findings();
  final _swept = Set<PanelFxPlay>.identity();

  /// The panel plays seen ("basic on the hero"), the looks at which the
  /// effect layer drew a strip, a number, and the poison's drips.
  final plays = <String>[];
  int stripLooks = 0, numberLooks = 0, dripLooks = 0, looks = 0;

  /// The looks at which a clan card's accent was drawn (allowed).
  int accentLooks = 0;

  void look(String moment) {
    looks++;
    for (final layer in const [PanelFxLayer, CombatVfxLayer]) {
      for (final (painter, size) in _paintersOf(layer)) {
        if (layer == CombatVfxLayer) {
          // The attack is judged; a clan card's accent is counted only.
          final seen = _lookAtLayer(painter, size);
          if (seen.images > 0) stripLooks++;
          if (seen.texts > 0) numberLooks++;
          if (seen.accent > 0) accentLooks++;
          if (seen.line != null) {
            lines.add(
              '$moment, look $looks',
              painter,
              seen.line!,
              seen.lineAt!,
            );
          }
          if (seen.strange != null) {
            unknown.add(moment, painter, seen.strange!, seen.strangeAt!);
          }
          continue;
        }
        final rec = _paint(painter, size);
        // The drips alone: the same painter with every play over (the
        // plays run on a real clock, the fight on the test's).
        panelFx.frozenMs = double.maxFinite;
        final drips = _paint(painter, size);
        if (drips.drawn > 0) dripLooks++;
        lines.take(
          drips,
          _Draw.line,
          '$moment: the drips, look $looks',
          painter,
          size,
        );
        panelFx.frozenMs = null;
        lines.take(rec, _Draw.line, '$moment, look $looks', painter, size);
        unknown.take(rec, _Draw.unknown, moment, painter, size);
        // Each play in flight, from end to end, on the fight's own painter.
        for (final p in List.of(panelFx.active)) {
          if (_swept.contains(p)) continue;
          final what =
              '${_panelFxOf(p)} on '
              '${p.onFoe ? 'foe ${p.index + 1}' : 'the hero'}'
              '${p.strong ? ', strong' : ''}${p.crit ? ', critical' : ''}';
          final seen = _sweepPanel(
            painter,
            size,
            p.startMs,
            p.length,
            '$moment: $what',
            lines,
            unknown,
          );
          panelFx.frozenMs = null;
          // A play the painter was not yet built with is met again.
          if (seen.drawn == 0) continue;
          _swept.add(p);
          plays.add(what);
        }
      }
    }
  }
}

/// Opens a story fight (the app, then FightScreen pushed) where the hero's
/// only die face is the skill [skillId], against a thug too sturdy to fall,
/// rolls and confirms, and watches the effect layers for four seconds.
Future<_FightWatch> _storyFight(WidgetTester tester, String skillId) async {
  mockTts();
  SharedPreferences.setMockInitialValues({
    'combat_dice_speed': 'quad',
    'tutorial_enabled': false,
    'gamedb_dice': jsonEncode({
      ..._table('dice'),
      'qa_line_die': {
        'diceName': 'qa_line_die',
        'numberOfFaces': 1,
        'faces': [
          {
            'faceName': 'Test',
            'type': 'Skill',
            'value': 0,
            'linkedSkillID': skillId,
            'element': 'None',
          },
        ],
      },
    }),
  });
  usePhone(tester, const Size(600, 1600));
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
      child: const MyApp(),
    ),
  );
  addTearDown(() => closeFoesApp(tester));
  await story.settle(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  await tester.runAsync(
    () => container
        .read(playerSessionProvider.notifier)
        .loadSession(
          PlayerSession.fromJson({
            'raceId': 'human',
            'professionId': _skill(skillId)['restrictedProfessionID'] ?? 'mage',
            'ownedDiceIds': ['qa_line_die'],
            'equippedDiceId': 'qa_line_die',
            'maxHealth': 400,
            'currentHealth': 400,
          }),
        ),
  );
  final thug = {
    ..._table('enemies')['slum_thug'] as Map<String, dynamic>,
    'maxHealth': 900,
    'skillMoves': <dynamic>[],
  };
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(
        MaterialPageRoute<bool>(
          builder: (_) => FightScreen(
            enemyId: 'slum_thug',
            enemy: thug,
            modifiers: const EncounterModifiers(
              forcedCondition: BattlefieldCondition.highGround,
              forcedGoal: FightGoal.slay,
            ),
          ),
        ),
      );
  await story.settle(tester);
  await tester.tap(find.text('Enter Battle'));
  await story.settle(tester);
  // The story's fight has the one layer; the panel effects are the Tower's.
  expect(find.byType(CombatVfxLayer), findsOneWidget);
  expect(
    find.byType(PanelFxLayer),
    findsNothing,
    reason:
        'the story\'s fight now has the Tower\'s panel effects: play '
        'every skill on them here too',
  );
  await story.tapWhenEnabled(tester, 'Roll Dice');
  await story.pumpUntil(tester, () => story.shows('Confirm'));
  await story.tapWhenEnabled(tester, 'Confirm');
  final watch = _FightWatch();
  for (var i = 0; i < 80; i++) {
    await tester.pump(foesStep);
    watch.look('the story fight, $skillId');
  }
  return watch;
}

void main() {
  pinTodaysFightPage();
  // What a test loaded stays in these caches as futures of its own zone: the
  // next test's fight would wait on them for ever.
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() {
    panelFx.clear();
    vfxVectorFallback = false;
  });

  test('the vector effects drawn by code are switched off', () {
    expect(
      vfxVectorFallback,
      isFalse,
      reason:
          'vfxVectorFallback (lib/widgets/combat_vfx.dart) is on: every '
          'skill would draw its vector effect, lines and all, wherever a '
          'strip is not in yet',
    );
  }, skip: _info);

  group('the Tower\'s panel effects (PanelFxLayer)', () {
    testWidgets(
      'every skill and every spell, as a hit of the real fight: no '
      'generated line at any instant of the effect it starts',
      (tester) async {
        await _loadStrips(tester);
        addTearDown(() => closeFoesApp(tester));
        final fight = await openFoesFight(
          tester,
          floor: foesPlainFloor,
          ambush: false,
          extraPrefs: {'combat_dice_speed': 'quad'},
        );
        await fight.stepUntil(
          (l) => !l.foesTurn && l.rollEnabled,
          'the board to be the player\'s',
        );
        expect(
          find.byType(PanelFxLayer),
          findsOneWidget,
          reason: 'the Tower\'s fight has no panel effect layer',
        );
        final events = ProviderScope.containerOf(
          tester.element(find.byType(PanelFxLayer)),
        ).read(fightEventsProvider);
        final lines = _Findings(), unknown = _Findings();
        final kinds = <String, int>{};
        final blind = <String>[];
        var plays = 0;

        // One hit published as the fight publishes it; the fight's own
        // listener (_onFxHit) picks the effect and starts it.
        Future<void> hit(
          String who,
          FightHitEvent e, {
          bool count = false,
        }) async {
          panelFx.active.clear();
          panelFx.frozenMs = 0;
          events.hit(e);
          expect(
            panelFx.active,
            hasLength(1),
            reason:
                '$who: the fight started no panel effect for this hit '
                '(${panelFx.active.length}): the guard knows no path for it',
          );
          final play = panelFx.active.single;
          await tester.pump(const Duration(milliseconds: 16));
          final (painter, size) = _paintersOf(PanelFxLayer).single;
          final fx = _panelFxOf(play);
          if (count) kinds[fx] = (kinds[fx] ?? 0) + 1;
          plays++;
          final label = '$who [$fx${play.strong ? ', strong' : ''}]';
          final seen = _sweepPanel(
            painter,
            size,
            0,
            play.length,
            label,
            lines,
            unknown,
          );
          // Every panel effect flashes its panel's frame.
          if (seen.frames == 0) blind.add(label);
        }

        FightHitEvent strike(
          String? id,
          String element, {
          bool strong = false,
          FightHitKind kind = FightHitKind.strike,
        }) => FightHitEvent(
          kind: kind,
          target: strong ? _foe1 : _foe0,
          source: _heroTarget,
          amount: strong ? 40 : 12,
          power: strong ? maxVfxPower : 1.0,
          crit: strong && kind == FightHitKind.strike,
          element: element,
          skillId: id,
          round: 1,
        );

        for (final id in _skills.keys) {
          final element = _elementOf(_skill(id));
          await hit(
            '$id (the hero\'s face on a foe)',
            strike(id, element),
            count: true,
          );
          await hit(
            '$id (the hero\'s face on a foe, a critical)',
            strike(id, element, strong: true),
          );
          await hit(
            '$id (a foe\'s move on the hero)',
            FightHitEvent(
              kind: FightHitKind.foeMove,
              target: _heroTarget,
              source: _foe0,
              amount: 9,
              power: 1.0,
              crit: false,
              element: element,
              skillId: id,
              round: 1,
            ),
          );
        }
        for (final id in _spells.keys) {
          final element = _elementOf(_spells[id] as Map<String, dynamic>);
          await hit(
            '$id (a spell on a foe)',
            strike(id, element, kind: FightHitKind.spell),
            count: true,
          );
          await hit(
            '$id (a spell on a foe, a mighty one)',
            strike(id, element, kind: FightHitKind.spell, strong: true),
          );
        }
        // A plain Attack face in every element, and a foe's plain attack.
        for (final element in vfxElementNames) {
          await hit('a plain $element Attack face', strike(null, element));
          await hit(
            'a plain $element Attack face, a critical',
            strike(null, element, strong: true),
          );
        }
        await hit(
          'a foe\'s plain attack',
          const FightHitEvent(
            kind: FightHitKind.foeMove,
            target: _heroTarget,
            source: _foe0,
            amount: 6,
            power: 1.0,
            crit: false,
            element: 'None',
            skillId: '',
            round: 1,
          ),
        );

        // A poison tick on each side, then the drips of a poisoned foe.
        for (final target in const [_foe0, _heroTarget]) {
          panelFx.active.clear();
          panelFx.frozenMs = 0;
          events.tick(
            FightStatusTickEvent(
              target: target,
              amount: 2,
              status: StatusEffectType.poison,
              round: 2,
            ),
          );
          expect(
            panelFx.active,
            hasLength(1),
            reason: 'a poison tick started no panel effect',
          );
          final play = panelFx.active.single;
          await tester.pump(const Duration(milliseconds: 16));
          final (painter, size) = _paintersOf(PanelFxLayer).single;
          final label = 'a poison tick on ${target.id} [${_panelFxOf(play)}]';
          final seen = _sweepPanel(
            painter,
            size,
            0,
            play.length,
            label,
            lines,
            unknown,
          );
          if (seen.frames == 0) blind.add(label);
          plays++;
        }
        panelFx.active.clear();
        panelFx.previewPoison.add(0);
        var drips = 0;
        for (var ms = 0.0; ms < 1500; ms += 100) {
          panelFx.frozenMs = ms;
          await tester.pump(const Duration(milliseconds: 16));
          final (painter, size) = _paintersOf(PanelFxLayer).single;
          final rec = _paint(painter, size);
          drips += rec.of(_Draw.fill);
          lines.take(
            rec,
            _Draw.line,
            'the drips of a poisoned foe [drips]',
            painter,
            size,
          );
          unknown.take(rec, _Draw.unknown, 'the drips', painter, size);
        }
        panelFx.clear();

        // The recording saw the effects.
        expect(
          unknown.isEmpty,
          isTrue,
          reason:
              'the panel effects make a canvas call this guard has no '
              'rule for (add it to _classOf):\n$unknown',
        );
        expect(
          blind,
          isEmpty,
          reason:
              'these hits drew no frame flash: the recording does not '
              'see the effect and would check nothing',
        );
        expect(
          drips,
          greaterThan(50),
          reason: 'the drips of a poisoned foe were not drawn',
        );
        expect(
          kinds.keys.toSet(),
          {'basic', 'fire', 'poison fist'},
          reason:
              'the skills and spells no longer reach the three panel '
              'effects: $kinds',
        );
        expect(plays, _skills.length * 3 + _spells.length * 2 + 23);
        debugPrint(
          'Panel effects of ${_skills.length} skills and '
          '${_spells.length} spells: $kinds',
        );

        expect(
          lines.isEmpty,
          isTrue,
          reason:
              'a skill\'s effect draws a generated line on the Tower\'s '
              'panels (the user, 6 December 2026: "remove the lines code '
              'generated triggered on almost every skill"):\n$lines',
        );
      },
      timeout: const Timeout(Duration(minutes: 3)),
      skip: _info,
    );

    testWidgets(
      'a real Tower fight: a blow on a foe, a foe\'s blow on the hero and '
      'the poison of the Venomous thug draw no generated line',
      (tester) async {
        await _loadStrips(tester);
        addTearDown(() => closeFoesApp(tester));
        final fight = await openFoesFight(
          tester,
          floor: foesPlainFloor,
          ambush: false,
          extraPrefs: {'combat_dice_speed': 'quad'},
        );
        final watch = _FightWatch();
        var moment = 'round 1';
        fight.onStep = (_) => watch.look(moment);
        // The hero's hand, the foes' turn (the Venomous thug poisons), then
        // the second round begins and the poison ticks.
        await fight.playHand();
        await fight.watchFoesTurn(poking: false);
        moment = 'round 2';
        await fight.playHand();
        for (var i = 0; i < 40; i++) {
          await fight.step();
        }
        final seen =
            'Seen: ${watch.plays.join('; ')}; the effect layer drew '
            'a strip at ${watch.stripLooks} look(s) of ${watch.looks}, a '
            'number at ${watch.numberLooks}, the drips alone at '
            '${watch.dripLooks}.';
        debugPrint(seen);
        // The witnesses: each moment was really on screen.
        expect(watch.unknown.isEmpty, isTrue, reason: '${watch.unknown}');
        expect(
          watch.plays.where((p) => p.contains('on foe')),
          isNotEmpty,
          reason: 'no blow of the hero\'s was seen on a foe\'s panel. $seen',
        );
        expect(
          watch.plays.where((p) => p.contains('on the hero')),
          isNotEmpty,
          reason: 'no foe\'s blow was seen on the hero\'s panel. $seen',
        );
        expect(
          watch.plays.where((p) => p.startsWith('poison tick')),
          isNotEmpty,
          reason:
              'the hero\'s poison never ticked: the Venomous thug no '
              'longer poisons in round 1 of this seed. $seen',
        );
        expect(
          watch.dripLooks,
          greaterThan(0),
          reason: 'the drips of the poisoned hero were not seen. $seen',
        );
        expect(
          watch.stripLooks,
          greaterThan(0),
          reason: 'the effect layer drew no strip. $seen',
        );
        expect(
          watch.numberLooks,
          greaterThan(0),
          reason: 'the effect layer drew no number. $seen',
        );
        expect(
          watch.lines.isEmpty,
          isTrue,
          reason:
              'a generated line is drawn by the effect layers of a real '
              'Tower fight:\n${watch.lines}\n$seen',
        );
      },
      timeout: const Timeout(Duration(minutes: 3)),
      skip: _info,
    );
  });

  group(
    'the effect layer of every fight, story and Tower (CombatVfxLayer)',
    () {
      testWidgets(
        'every skill, every spell and every plain attack: the attack draws '
        'no generated line at any instant (a clan card\'s accent is not '
        'judged)',
        (tester) async {
          final run = await _everySkill(tester);
          _expectSeen(run);
          expect(vfxVectorFallback, isFalse);
          expect(
            run.lines.isEmpty,
            isTrue,
            reason:
                'an attack draws a generated line on the fight\'s effect '
                'layer, story and Tower alike (the user, 6 December 2026: "The '
                'only ones I wanted to remove from now are the lines on the '
                'attack, like slashes during combat"):\n${run.lines}',
          );
        },
        timeout: const Timeout(Duration(minutes: 3)),
        skip: _info,
      );

      // Allowed by design. The user, 6 December 2026: "The only ones I wanted
      // to remove from now are the lines on the attack, like slashes during
      // combat." The clan cards' accents (the sparks and ring of a fusion, the
      // chevrons of an ascension, the sigil's rings of a sub-clan's skill, the
      // rune fragments of a secret) are lines and shapes drawn by code and
      // STAY: do not remove them to make a line guard pass.
      testWidgets(
        'the clan cards keep their accent: each of the four still draws its '
        'own lines over the strip, for every skill that carries it',
        (tester) async {
          final run = await _everySkill(tester);
          _expectSeen(run);
          final faces = [
            for (final p in run.played)
              if (p.burst.who.endsWith('(the hero\'s face)')) p,
          ];
          for (final accent in VfxAccent.values) {
            final cards = faces.where((p) => p.burst.accent == accent).toList();
            if (accent == VfxAccent.none) {
              expect(
                cards.where((p) => p.accent > 0),
                isEmpty,
                reason: 'a skill that is no clan card draws an accent',
              );
              continue;
            }
            expect(
              cards,
              hasLength(10),
              reason:
                  'the ${accent.name} accent is no longer on ten skills '
                  '(${cards.length}): count them again',
            );
            expect(
              [
                for (final p in cards)
                  if (p.accentLines == 0) p.burst.who,
              ],
              isEmpty,
              reason:
                  'the ${accent.name} accent of these clan cards no longer '
                  'draws its lines: the user asked for the attack\'s slashes '
                  'to go, not for the accents',
            );
          }
        },
        timeout: const Timeout(Duration(minutes: 3)),
        skip: _info,
      );

      testWidgets(
        'every style at every tier, a blow or not, and the marks the fight '
        'plays itself (critical, miss, stun, weaken, phase): no generated '
        'line',
        (tester) async {
          await _loadStrips(tester);
          final run = await _playBursts(tester, [
            for (final style in VfxStyle.values)
              for (final tier in VfxTier.values)
                for (final blow in const [true, false])
                  _Burst(
                    '${style.name} ${blow ? 'with' : 'without'} a number',
                    style,
                    element: tier.index.isEven ? 'Fire' : 'None',
                    text: blow ? '-7' : null,
                    textKind: blow ? VfxTextKind.damage : VfxTextKind.info,
                    power: vfxPowerOfTier(tier),
                  ),
          ]);
          _expectSeen(run);
          expect(
            run.lines.isEmpty,
            isTrue,
            reason:
                'a style draws a generated line with vfxVectorFallback '
                'off:\n${run.lines}',
          );
        },
        timeout: const Timeout(Duration(minutes: 3)),
        skip: _info,
      );

      testWidgets(
        'a real story fight, a plain skill (Fireball) rolled and played: '
        'its strip and its number, no generated line',
        (tester) async {
          await _loadStrips(tester);
          final watch = await _storyFight(tester, 'fireball');
          expect(watch.unknown.isEmpty, isTrue, reason: '${watch.unknown}');
          expect(
            watch.stripLooks,
            greaterThan(0),
            reason:
                'the story fight\'s effect layer drew no strip in the 4 s '
                'after Confirm: the guard would check nothing',
          );
          expect(
            watch.numberLooks,
            greaterThan(0),
            reason: 'the story fight\'s effect layer drew no number',
          );
          expect(
            watch.lines.isEmpty,
            isTrue,
            reason:
                'a generated line is drawn by the effect layer of a real '
                'story fight:\n${watch.lines}',
          );
        },
        timeout: const Timeout(Duration(minutes: 3)),
        skip: _info,
      );

      testWidgets(
        'a real story fight, a clan card (a secret technique) rolled and '
        'played: its accent is drawn, and the attack draws no generated line',
        (tester) async {
          await _loadStrips(tester);
          const id = 'mage_tear_sight';
          expect(
            vfxAccentOf(_skill(id)),
            VfxAccent.secret,
            reason: '$id is no longer a secret technique: pick another',
          );
          final watch = await _storyFight(tester, id);
          expect(watch.unknown.isEmpty, isTrue, reason: '${watch.unknown}');
          expect(
            watch.stripLooks,
            greaterThan(0),
            reason:
                'the story fight\'s effect layer drew no strip in the 4 s '
                'after Confirm: the guard would check nothing',
          );
          // The accent stays (the user's decision): it is seen, not judged.
          expect(
            watch.accentLooks,
            greaterThan(0),
            reason:
                'the secret technique\'s accent was not drawn in the '
                'story fight',
          );
          expect(
            watch.lines.isEmpty,
            isTrue,
            reason:
                'the attack of a clan card draws a generated line in a '
                'real story fight (its accent set apart):\n${watch.lines}',
          );
        },
        timeout: const Timeout(Duration(minutes: 3)),
        skip: _info,
      );
    },
  );

  // Information only, never run with the rest: what the switched-off vector
  // effects would draw. QA_SKILL_LINES_INFO=1 flutter test <this file>.
  testWidgets('information: the skills that would draw a line with the vector '
      'effects switched on', (tester) async {
    expect(
      PixelStrips.ready(allPixelVfxAssets),
      isFalse,
      reason: 'the strips are in: the vector effects no longer play',
    );
    vfxVectorFallback = true;
    final run = await _playBursts(tester, [
      for (final id in _skills.keys) _burstsOfSkill(id).first,
      for (final id in _spells.keys) _burstOfSpell(id),
    ]);
    vfxVectorFallback = false;
    final byStyle = <String, List<String>>{}, clean = <String>{};
    for (final p in run.played) {
      final id = p.burst.who.split(' ').first;
      if (p.lined) {
        byStyle.putIfAbsent(p.burst.style.name, () => []).add(id);
      } else {
        clean.add('${p.burst.style.name}: $id');
      }
    }
    debugPrint(
      'With vfxVectorFallback on and no strip in, '
      '${run.played.where((p) => p.lined).length} of ${run.played.length} '
      'skills and spells draw a line.\n'
      '${[for (final e in byStyle.entries) '${e.key} (${e.value.length}): ${e.value.join(', ')}'].join('\n')}\nNo line: ${clean.join('; ')}\n${run.lines}',
    );
  }, skip: !_info);
}
