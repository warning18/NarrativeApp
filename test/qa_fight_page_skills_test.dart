// QA tool: every skill, merge and spell a hero can own in the Tower, and every
// foe's skill, played once on the Tower's fight page, with four pictures each
// and what went wrong with its effect. Not played in CI.
//
//   QA_SKILLS=<folder> flutter test test/qa_fight_page_skills_test.dart
//
// QA_SKILLS_ONLY=<text>  only the names that hold it
// QA_SKILLS_PART=1/4     one part of the list, to share it between runs
// QA_SKILLS_GIANT=1      against the giant of floor 20
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/combat_vfx.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

final _env = Platform.environment;

const _callings = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];
const _foes = ['street_bandit', 'demon_imp', 'white_soldier'];

/// What is played: a hero's skill, a hero's spell or a foe's skill.
typedef _Case = ({String kind, String id, String calling, int foes});

List<_Case> _cases() {
  final out = <_Case>[];
  var n = 0;
  // QA_SKILLS_FOES=3 sets every case against three foes.
  final foes = int.tryParse(_env['QA_SKILLS_FOES'] ?? '');
  void add(String kind, String id, String calling) => out.add((
        kind: kind,
        id: id,
        calling: calling,
        foes: foes ?? 1 + n++ % 3,
      ));
  gameData('skills').forEach((id, v) {
    final skill = v as Map<String, dynamic>;
    final calling = skill['restrictedProfessionID'] as String? ?? '';
    if (skill['restrictedProfessionID'] == 'basic' ||
        !towerSkillRaisable(skill)) {
      return;
    }
    add('skill', id, _callings.contains(calling) ? calling : _callings[n % 5]);
  });
  gameData('spells').forEach(
    (id, v) =>
        add('spell', id, (v as Map<String, dynamic>)['professionID'] as String),
  );
  final moves = <String>{
    for (final e in gameData('enemies').values)
      for (final m in (e as Map<String, dynamic>)['skillMoves'] as List? ??
          const <dynamic>[])
        (m as Map<String, dynamic>)['skillID'] as String,
  };
  for (final id in moves) {
    add('foe', id, 'warrior');
  }
  return out;
}

Rect? _rect(Finder f) {
  if (f.evaluate().isEmpty) return null;
  final box = f.evaluate().first.renderObject;
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
}

void main() {
  final folder = _env['QA_SKILLS'];
  if (folder == null) {
    test('the skills are played only with QA_SKILLS', () {});
    return;
  }
  testWidgets('every skill on the page', (tester) async {
    Directory(folder).createSync(recursive: true);
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(loadPhoneSerif);
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
    final onError = FlutterError.onError;
    final giant = _env['QA_SKILLS_GIANT'] == '1';
    final [part, parts] = [
      for (final p in (_env['QA_SKILLS_PART'] ?? '1/1').split('/'))
        int.parse(p),
    ];
    final log = File('$folder/log-$part.txt')..writeAsStringSync('');
    var on = '';
    FlutterError.onError = (d) => log.writeAsStringSync(
          '$on: ERROR ${d.exceptionAsString().split('\n').first}\n',
          mode: FileMode.append,
        );
    for (final (i, c) in _cases().indexed) {
      if (i % parts != part - 1) continue;
      on = '${c.kind} ${c.id}';
      if (!RegExp(_env['QA_SKILLS_ONLY'] ?? '').hasMatch(on)) continue;
      final foes = giant ? 1 : c.foes;
      final still = Still(
        '${c.kind}-${c.id}',
        (_) async {},
        calling: c.calling,
        floor: giant ? 20 : 3,
        faces: [if (c.kind == 'skill') skillFace(c.id) else attack()],
        foes: giant
            ? [
                (
                  'claimant_morrow',
                  foe(
                    'claimant_morrow',
                    health: 300,
                    move: c.kind == 'foe' ? c.id : null,
                  ),
                ),
              ]
            : [
                for (final id in _foes.take(foes))
                  (
                    id,
                    foe(id, health: 300, move: c.kind == 'foe' ? c.id : null),
                  ),
              ],
        session: {
          'maxHealth': 300,
          'currentHealth': 200,
          if (c.kind == 'spell') 'knownSpellIds': [c.id],
        },
      );
      final s = await openStill(tester, still, AppLanguage.en, folder);
      final wrong = <String>{};
      final shown = <String>{};
      final seen = <Object>{};
      // Every effect that plays, and where.
      void look() {
        final layer = find.descendant(
          of: find.byType(CombatVfxLayer),
          matching: find.byType(CustomPaint),
        );
        for (final e in layer.evaluate()) {
          final painter = (e.widget as CustomPaint).painter;
          if (painter == null) continue;
          for (final b in (painter as dynamic).bursts as List) {
            final burst = b as VfxBurst;
            if (burst.startAt == null || !seen.add(burst)) continue;
            final at = globalRectOf(burst.target) ?? burst.targetFallback;
            shown.add(
              '${burst.painted == null ? burst.style.name : 'painted'}'
              '${burst.text == null ? '' : ' "${burst.text}"'}',
            );
            if (at == null) {
              wrong.add('${burst.style.name} has no place');
              continue;
            }
            if (!(Offset.zero &
                    tester.view.physicalSize / tester.view.devicePixelRatio)
                .contains(at.center)) {
              wrong.add('${burst.style.name} plays off the screen ($at)');
            }
            if (burst.text case final text?) {
              final size = Size(text.length * 11.0, 20);
              final number = vfxTextOffset(burst, at, size, .4) & size;
              for (final e in keyed((k) => k == 'fight_plate_hp').evaluate()) {
                final hp = _rect(find.byElementPredicate((x) => x == e));
                if (hp != null && hp.overlaps(number)) {
                  wrong.add('"$text" lies on a health number');
                }
              }
            }
          }
        }
      }

      final hitsBefore = s.hits.length;
      Future<void> frames(List<int> at) async {
        var t = 0;
        for (final next in at) {
          for (; t < next; t++) {
            await s.tick();
            look();
          }
          await s.shot('$next', ratio: 1);
        }
      }

      if (c.kind == 'spell') {
        // Enough mana first: the dice of the first rounds give none here.
        await s.page.press(s.page.live(keyed((k) => k == 'spells_button')));
        await s.tick(10);
        if (_rect(keyed((k) => k == 'spells_panel')) case final list?) {
          if (!const Rect.fromLTWH(
                0,
                0,
                360,
                800,
              ).inflate(1).contains(list.topLeft) ||
              !const Rect.fromLTWH(
                0,
                0,
                360,
                800,
              ).inflate(1).contains(list.bottomRight)) {
            wrong.add('the spell list opens off the screen: $list');
          }
        } else {
          wrong.add('no spell button, or a list that does not open');
        }
        await s.tick(10);
        await s.page.press(keyed((k) => k == 'spell_row_${c.id}'));
        await s.tick(10);
        final rows = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(ListTile),
        );
        if (rows.evaluate().isNotEmpty) {
          await tester.tap(rows.last, warnIfMissed: false);
        }
        await frames([8, 16, 26, 40]);
      } else {
        await s.roll();
        if (foes > 1) await s.page.aimAt(foes - 1);
        await s.shot('rolled', ratio: 1);
        await s.confirm();
        if (c.kind == 'foe') {
          await s.until(
            () => keyed(
              (k) => k.startsWith('foe_die_acting_') || k == 'foe_turn_skip',
            ).evaluate().isNotEmpty,
            200,
          );
          await frames([8, 16, 26, 40]);
        } else {
          await frames([8, 16, 26, 40]);
        }
      }
      final hits = [
        for (final h in s.hits.skip(hitsBefore))
          '${h.target.isFoe ? 'foe ${h.target.index}' : 'hero'} -${h.amount}',
      ];
      log.writeAsStringSync(
        '$on (${c.calling}, $foes foe${foes > 1 ? 's' : ''}): '
        'hits $hits; shown $shown'
        '${shown.isEmpty ? '; NOTHING SHOWN' : ''}'
        '${wrong.isEmpty ? '' : '; WRONG $wrong'}\n',
        mode: FileMode.append,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }
    FlutterError.onError = onError;
  }, timeout: const Timeout(Duration(hours: 1)));
}
