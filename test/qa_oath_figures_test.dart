// QA guard (the oaths' final rules, 30 December 2026): each number a card
// shows of an oath (TowerOathView, the {n}, {m} and {max} of its sentences)
// is what the fight does, at each of the oath's three steps. Every fight here
// is played on the fight's page, against the same fight with no oath.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_oath_terms.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

/// One round as the page played it.
typedef _Round = ({
  String die,
  int rerolls,
  int struck,
  int foeLost,
  int taken,
  int heroChange,
  String? momentum
});

/// The app a test has open, and the die's faces it was opened with.
(Scene, List<Map<String, dynamic>>)? _open;

Future<List<_Round>> _play(
    WidgetTester tester, TowerOath? oath, int step, int rounds,
    {required List<Map<String, dynamic>> faces,
    int foeDamage = 0,
    bool rerolls = false,
    bool momentum = false}) async {
  rootBundle.clear();
  InkSprites.reset();
  // The momentum's count is written on the old page only.
  simpleFightPage = !momentum;
  final still = Still('oath', (_) async {},
      faces: faces,
      foes: [
        (
          'street_bandit',
          foe('street_bandit', health: 900, also: {
            'weakTo': <String>[],
            'resists': <String>[],
            'damage': foeDamage,
            'phases': <dynamic>[],
          })
        )
      ],
      oath: oath == null ? null : TowerOathTerms.of(oath, step),
      session: const {'maxHealth': 900, 'currentHealth': 800});
  // The dice are the app's, read as it opens: the same faces play on in it.
  final Scene s;
  if (_open case (final Scene scene, final dice) when identical(dice, faces)) {
    // Its own scene: a scene hears the hits once for each fight pushed in it.
    s = Scene(tester, scene.name, scene.lang, scene.folder, scene.boundary);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await s.tick(20);
    await pushStill(s, still);
  } else {
    s = await openStill(tester, still, AppLanguage.en, '', prefs: const {
      'combat_dice_speed': 'quad',
      'fight_action_pace': 'fast'
    });
    _open = (s, faces);
  }
  int health(String who) =>
      int.parse(RegExp(r'(\d+)/').firstMatch(s.now[who]!)!.group(1)!);
  final played = <_Round>[];
  for (var r = 0; r < rounds; r++) {
    await s.roll();
    var again = 0;
    while (rerolls && s.page.canReroll) {
      await s.page.reroll();
      again++;
      await s.tick(6);
      await s.until(() => s.page.canConfirm);
      await s.tick(6);
    }
    final die = s.now['dice']!;
    final (foeWas, heroWas, hits) =
        (health('foes'), health('hero'), s.hits.length);
    await s.round();
    final of = s.hits.skip(hits);
    int sum(Iterable<int> n) => n.fold(0, (a, b) => a + b);
    played.add((
      die: die,
      rerolls: again,
      struck: sum([
        for (final h in of)
          if (h.kind.name == 'strike') h.amount
      ]),
      foeLost: foeWas - health('foes'),
      taken: sum([
        for (final h in of)
          if (h.kind.name == 'foeMove') h.amount
      ]),
      heroChange: health('hero') - heroWas,
      momentum: momentum
          ? [
              for (final e in find.byType(Text).evaluate())
                if ((e.widget as Text).data case final String t
                    when RegExp(r'^\d/3$').hasMatch(t))
                  t
            ].firstOrNull
          : null,
    ));
  }
  return played;
}

/// A test of fights: the app is closed at its end, its timers run out.
void _fights(String name, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  tearDown(() {
    simpleFightPage = was;
    _open = null;
  });

  const steps = [1, 2, 3];
  TowerOathView card(TowerOath o, int step) =>
      TowerOathTerms.of(o, step).view();
  final attacks = [attack('None', 6)];

  _fights('Dominion: attacks and skills hit by the card, a roll fewer',
      (tester) async {
    final a =
        (await _play(tester, null, 0, 1, faces: attacks, rerolls: true)).single;
    for (final n in steps) {
      final hit = (await _play(tester, TowerOath.dominion, n, 1,
              faces: attacks, rerolls: true))
          .single;
      final v = card(TowerOath.dominion, n);
      expect(hit.struck - a.struck, v.gainFigure, reason: 'attack, step $n');
      expect(a.rerolls - hit.rerolls, v.costFigure, reason: 'rolls, step $n');
    }
    final skills = [skillFace('power_strike')];
    final k = (await _play(tester, null, 0, 1, faces: skills)).single;
    for (final n in steps) {
      final hit =
          (await _play(tester, TowerOath.dominion, n, 1, faces: skills)).single;
      expect(hit.struck - k.struck, card(TowerOath.dominion, n).skillGainFigure,
          reason: 'skill, step $n');
    }
  });

  _fights('Vigil: heals and hits by the card', (tester) async {
    final plain = await _play(tester, null, 0, 2, faces: attacks);
    expect(plain.last.heroChange, 0);
    for (final n in steps) {
      final v = card(TowerOath.vigil, n);
      final sworn = await _play(tester, TowerOath.vigil, n, 2, faces: attacks);
      expect(plain.first.struck - sworn.first.struck, v.costFigure,
          reason: 'step $n');
      for (final r in sworn) {
        expect(r.heroChange, v.gainFigure, reason: 'step $n');
      }
    }
  });

  _fights('Mire: the poison on the foe and on the hero is the card\'s',
      (tester) async {
    for (final n in steps) {
      final v = card(TowerOath.mire, n);
      final sworn = await _play(tester, TowerOath.mire, n, n == 1 ? 5 : 3,
          faces: attacks);
      var held = 0;
      for (final (i, r) in sworn.indexed) {
        held = (held + v.gainFigure).clamp(0, v.mireCap!);
        expect(r.foeLost - r.struck, held, reason: 'step $n, round ${i + 1}');
      }
      expect(held, v.mireCap, reason: 'the poison reaches its most');
      expect(-sworn.first.heroChange, v.costFigure, reason: 'step $n');
    }
  });

  _fights('The Compact: what is blocked strikes back by the card',
      (tester) async {
    // A blow blocked whole, then an attack (the seed's first two faces).
    final faces = [attack('None', 9), guard];
    final plain = await _play(tester, null, 0, 2, faces: faces, foeDamage: 8);
    expect(plain.first.die, contains('Guard'));
    expect(plain.first.taken, 0);
    // The foe's blow is the same every round: the second lands whole.
    final blow = plain.last.taken;
    expect(blow, greaterThan(0));
    for (final n in steps) {
      final v = card(TowerOath.compact, n);
      final sworn = await _play(tester, TowerOath.compact, n, 2,
          faces: faces, foeDamage: 8);
      expect(sworn.last.struck - plain.last.struck,
          blow * v.gainFigure ~/ 100 - v.costFigure,
          reason: 'step $n');
    }
  });

  _fights('Crows: Momentum builds twice as fast and holds by the card',
      (tester) async {
    final plain = await _play(tester, null, 0, 2,
        faces: attacks, foeDamage: 8, momentum: true);
    expect([for (final r in plain) r.momentum], ['0/3', '0/3'],
        reason: 'one built a round, one lost to the blow');
    for (final n in steps) {
      var holds = card(TowerOath.crows, n).gainFigure;
      final sworn = await _play(tester, TowerOath.crows, n, 4,
          faces: attacks, foeDamage: 8, momentum: true);
      var count = 0;
      for (final (i, r) in sworn.indexed) {
        // A full count is spent on the strike, which builds the next one.
        count = ((count == 3 ? 0 : count) + 2).clamp(0, 3);
        if (holds-- <= 0) count = 0;
        // Full, the page writes a word and no number.
        expect(r.momentum, count == 3 ? isNull : '$count/3',
            reason: 'step $n, after round ${i + 1}');
      }
    }
  });
}
