// QA guard for the user's bug of 7 December 2026 (the screenshot
// docs/feedback/2026-12-07-place-skill-face-mismatch.jpg): on the Tower's
// "Place your new skill" step, the wheel said ATK/DEF on faces whose strip
// named Precision Thrust / Improvised Strike, and the strip's "before" icon
// was the new skill's. The wheel, the die and the strip each read the face
// from another place; none read it as the fight rolls it. Fixed by UX in
// v2.10.235.
//
// The rule guarded: for every slot of the step, the wheel's face, the die's
// face and, when the slot is chosen, the strip's "before" icon and name all
// name the face the die really holds, which is the one the fight rolls
// (fight_setup.dart: limitedFaceAssignments over the die's faces and the
// hero's picks, dice_faces.dart's faceSkillId, then a Bastion Carver's own
// faces, carver_bastion.dart's bastionFaces), the same source the Dice tab
// reads since v2.10.215 (test/qa_tower_dice_tab_skill_test.dart).
//
// What is real here: the climbs are seeded ones on the live rules, played by
// the engine's own bot (playTowerRun) up to a Level Up table that deals a
// skill card; from that table on everything is the real screen
// (TowerFloorScreen): the card is tapped and taken, the step opens, each
// slot is tapped in turn, "Place it here" confirms and the Dice tab is
// opened from its bookmark. For the second placement of a climb, the first
// is made through the real step on a numbered face (not the bot's pick), and
// the record that step saved is set in the bot's climb at its next skill
// table: the Tower has no way to play on from a save without the bot placing
// the skill itself.
//
// How a face is read: a skill face shows that skill's icon (SkillPixelIcon of
// that skill, or its picture) and no other; a plain face shows its value and
// its kind (ATK, DEF, HEAL, MANA) and no skill icon. Two leniencies, both
// the step's approved picture: the chosen slot may preview the new skill on
// the wheel and on the die, and an open face (a Skill face with nothing set
// on it, which rolls the generic Heavy Blow) may show the gold star.
// In the strip, what is drawn left of the new skill's icon is "before", the
// texts right of it are its wording. Since the user's « less is more » (round
// 2, 26 December 2026) only the chosen face has a name under it, and the strip
// comes up only when the choice loses something: it must be there then, before
// the tap on "Place it here", and must not be there over an open or empty
// face.
import 'dart:convert';
import 'dart:math' show max, min;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/carver_bastion.dart'
    show bastionSlamSkillId;
import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/widgets/empty_face.dart' show EmptyFaceMark;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_ink_tabs.dart'
    show towerFaceKindAbbr;
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_place_skill.dart';
import 'package:narrative_data_app/utils/pixel_icons/game_pixel_icons.dart';
import 'package:narrative_data_app/utils/pixel_icons/pixel_icon.dart';
import 'package:narrative_data_app/utils/pixel_icons/skill_icons.dart';
import 'package:narrative_data_app/widgets/rolling_die.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_die_as_rolled.dart';

/// The kind a plain face is drawn with (tower_face_disc), in either language:
/// a Defend face still can never wear another kind's word.
Set<String> _kindAbbr(String type) => {
      for (final lang in AppLanguage.values)
        if (towerFaceKindAbbr(type, lang).isNotEmpty)
          towerFaceKindAbbr(type, lang),
    };

const _skillIconDir = 'assets/icons/skills/';

/// A climb stopped at a Level Up table that deals a skill card.
class _Table {
  _Table(this.run, this.card);
  final TowerRun run;
  final int card;
  String get skill => run.offer[card].id;
}

class _Stop implements Exception {}

/// One face as the fight rolls it: the skill it casts (null: its own
/// action); [open]: a Skill face with nothing set on it.
typedef _Truth = ({String? skill, String type, String value, bool open});

String _say(_Truth t) => t.skill == null
    ? 'plain ${t.type} ${t.value}'
    : '${t.skill}${t.open ? ' (open face)' : ''}';

/// What one place of the step draws.
class _Shown {
  /// The skills whose icon is drawn (SkillPixelIcon's own skill).
  final Set<String> skills = {};

  /// The skill pictures drawn (two skills may share one).
  final Set<String> assets = {};
  final List<String> texts = [];

  /// The generic gold star of a skill face that names no skill.
  bool star = false;

  /// Rules 28's Empty Face mark (EmptyFaceMark, or the empty disc).
  bool empty = false;

  /// Widgets the reading could not look into (the die's glyphs, read as
  /// widgets): never silently taken for a match.
  final List<String> unread = [];

  bool get anySkill => skills.isNotEmpty || assets.isNotEmpty;

  /// Draws [skill]'s icon and no other skill's.
  bool isSkill(String skill) => skills.isNotEmpty
      ? skills.length == 1 && skills.single == skill
      : assets.length == 1 && assets.single == SkillIcons.pathFor(skill);

  /// Draws [skill]'s icon among what it draws.
  bool hasSkill(String skill) => skills.isNotEmpty
      ? skills.contains(skill)
      : assets.contains(SkillIcons.pathFor(skill));

  /// A plain face [type] [value]: its number and kind, no skill mark.
  bool isPlain(String type, String value) =>
      !anySkill &&
      !star &&
      !empty &&
      texts.contains(value) &&
      _kindAbbr(type).any(texts.contains);

  /// Names the face [t]; [openStar]: an open face may be the gold star.
  bool names(_Truth t, {bool openStar = true}) {
    if (unread.isNotEmpty) return false;
    final skill = t.skill;
    // Rules 28's Empty Face, nothing set on it: its own mark, no skill.
    if (skill == towerBlankSkillId) return empty && !anySkill && !star;
    // A real face drawn with the Empty Face's mark (QA's addition).
    if (empty) return false;
    if (skill == null) return isPlain(t.type, t.value);
    if (t.open && openStar && !anySkill) return true;
    return isSkill(skill);
  }

  @override
  String toString() {
    final marks = skills.isNotEmpty
        ? skills.join('+')
        : assets
            .map((a) => a.substring(_skillIconDir.length).split('.').first)
            .join('+');
    return [
      if (marks.isNotEmpty) 'icon $marks',
      if (star) 'star',
      if (empty) 'empty',
      if (texts.isNotEmpty) texts.join(' '),
      if (unread.isNotEmpty) 'unread $unread',
    ].join(', ').replaceAll('\n', ' ');
  }
}

/// What the widget [w] draws, read from the widget itself (the die's glyph
/// of a face it is not turned to is never built).
void _readWidget(Widget? w, _Shown into) {
  switch (w) {
    case null:
      return;
    case SkillPixelIcon():
      into.skills.add(w.skillId);
    case EmptyFaceMark():
      into.empty = true;
    case PixelIcon():
      if (w.assetPath.startsWith(_skillIconDir)) into.assets.add(w.assetPath);
    case Text():
      into.texts.add(w.data ?? w.textSpan?.toPlainText() ?? '');
    case Icon():
      if (w.icon == Icons.auto_awesome) into.star = true;
    case Container():
      _readWidget(w.child, into);
    case SingleChildRenderObjectWidget():
      _readWidget(w.child, into);
    case MultiChildRenderObjectWidget():
      for (final c in w.children) {
        _readWidget(c, into);
      }
    case ProxyWidget():
      _readWidget(w.child, into);
    default:
      into.unread.add('${w.runtimeType}');
  }
}

Rect _rectOf(Element e) {
  final box = e.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

final _line = find.byKey(const Key('tower_place_line'));

void main() {
  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  // The [nth] Level Up table of the seeded climb (live rules, the bot's play)
  // that deals a skill card a face can take.
  _Table tableOf(String calling, int seed, {int nth = 1}) {
    _Table? found;
    var seen = 0;
    try {
      playTowerRun(
          seed: seed,
          data: data,
          raceId: 'human',
          professionId: calling,
          onTable: (run, _) {
            if (run.table != TowerTableKind.levelUp) return;
            for (var i = 0; i < run.offer.length; i++) {
              if (run.offer[i].kind != TowerRewardKind.skill) continue;
              final taken = towerPick(run, data, i);
              if (towerPendingSkillOf(taken, data) != run.offer[i].id) continue;
              if (++seen < nth) return;
              found = _Table(run, i);
              throw _Stop();
            }
          });
    } on _Stop {
      // The table is found: the rest of the climb is not played.
    }
    expect(found, isNotNull,
        reason: 'the $calling of seed $seed never drew skill card $nth at a '
            'Level Up table: pick another seed');
    return found!;
  }

  // The faces of the die in play as the fight builds them (fight_setup.dart:
  // limitedFaceAssignments over the session's diceSkillAssignments of the
  // die; a face with a pick casts it, dice_faces.dart's faceSkillId).
  List<_Truth> fightFaces(TowerRun run) {
    final (faces: shown, :kept) = dieAsRolled(run, data);
    return [
      for (var i = 0; i < shown.length; i++)
        (
          skill: faceSkillId(shown[i], kept['$i']),
          type: '${shown[i]['type']}',
          value: '${shown[i]['value']}',
          open: isOpenSkillFace(shown[i]) && (kept['$i'] ?? '').isEmpty,
        ),
    ];
  }

  Future<void> settle(WidgetTester tester, [int n = 10]) =>
      settleRounds(tester, rounds: n, realMs: 40);

  Future<void> pumpFloor(WidgetTester tester) async {
    // A fresh scope each time: the run is read again from the save.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        child: const MaterialApp(
            debugShowCheckedModeBanner: false, home: TowerFloorScreen())));
    await settle(tester, 30);
  }

  Future<TowerRun> savedRun(WidgetTester tester) async {
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    final raw = prefs.getString(towerRunPrefsKey);
    expect(raw, isNotNull, reason: 'the climb is saved under its real key');
    return TowerRun.fromJson(jsonDecode(raw!) as Map<String, dynamic>);
  }

  // What is drawn under [root] (built elements).
  _Shown shownOf(Finder root) {
    final out = _Shown();
    Iterable<T> all<T extends Widget>() => find
        .descendant(of: root, matching: find.byType(T), matchRoot: true)
        .evaluate()
        .map((e) => e.widget as T);
    out.skills.addAll(all<SkillPixelIcon>().map((w) => w.skillId));
    out.assets.addAll(all<PixelIcon>()
        .map((w) => w.assetPath)
        .where((a) => a.startsWith(_skillIconDir)));
    out.texts.addAll(
        all<Text>().map((w) => w.data ?? w.textSpan?.toPlainText() ?? ''));
    out.star = all<Icon>().any((w) => w.icon == Icons.auto_awesome);
    out.empty = all<EmptyFaceMark>().isNotEmpty ||
        find
            .descendant(
                of: root,
                matching: find.byKey(const Key('tower_face_disc_empty')),
                matchRoot: true)
            .evaluate()
            .isNotEmpty;
    return out;
  }

  // Slot [i] of the ring: every plate wears its own key (v2.10.307: the
  // plates of the die's material on a ring round the small die).
  Finder slotOf(int i) => find.byKey(Key('tower_place_slot_$i'));

  // The die's face [i] as the die draws it (RollingDie.glyphOf), or null
  // when the step draws no die of its own.
  _Shown? dieFace(int i) {
    final die = find.descendant(
        of: find.byType(TowerPlaceSkill), matching: find.byType(RollingDie));
    if (die.evaluate().isEmpty) return null;
    final glyph = (die.evaluate().first.widget as RollingDie).glyphOf;
    if (glyph == null) return null;
    final out = _Shown();
    _readWidget(glyph(i), out);
    return out;
  }

  // The strip: the new skill's icon ("after", the rightmost skill icon),
  // what is drawn left of it ("before") and the texts right of it.
  // Null when the step shows no strip (it says nothing is lost).
  ({_Shown before, _Shown after, String words})? stripOf() {
    final strip = find.byKey(const Key('tower_place_strip'));
    if (strip.evaluate().isEmpty) return null;
    expect(find.descendant(of: strip, matching: _line), findsOneWidget,
        reason: 'the strip has its line');
    List<Element> of<T extends Widget>() => find
        .descendant(of: strip, matching: find.byType(T))
        .evaluate()
        .toList();
    final named = of<SkillPixelIcon>();
    final icons = named.isNotEmpty
        ? named
        : [
            for (final e in of<PixelIcon>())
              if ((e.widget as PixelIcon).assetPath.startsWith(_skillIconDir))
                e,
          ];
    final before = _Shown(), after = _Shown();
    final words = <String>[];
    if (icons.isEmpty) return (before: before, after: after, words: '');
    icons.sort((a, b) => _rectOf(a).left.compareTo(_rectOf(b).left));
    final edge = _rectOf(icons.last);
    for (final e in icons) {
      final into = identical(e, icons.last) ? after : before;
      final w = e.widget;
      if (w is SkillPixelIcon) into.skills.add(w.skillId);
      if (w is PixelIcon) into.assets.add(w.assetPath);
    }
    for (final e in of<Text>()) {
      final w = e.widget as Text;
      final text = w.data ?? w.textSpan?.toPlainText() ?? '';
      if (_rectOf(e).center.dx < edge.left) {
        before.texts.add(text);
      } else {
        words.add(text);
      }
    }
    before.star = of<Icon>().any((e) =>
        (e.widget as Icon).icon == Icons.auto_awesome &&
        _rectOf(e).center.dx < edge.left);
    return (before: before, after: after, words: words.join(' / '));
  }

  // Every text of the step.
  List<String> stepTexts() => shownOf(find.byType(TowerPlaceSkill)).texts;

  // The skill card [table] deals, taken at the real Level Up table: the
  // step is up, in [lang]. Returns the climb the screen saved.
  Future<TowerRun> reachStep(
      WidgetTester tester, _Table table, AppLanguage lang) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'app_language': lang.name,
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(table.run.toJson()),
    });
    usePhone(tester, const Size(384, 832));
    await pumpFloor(tester);
    await tester.tap(find.byKey(Key('tower_card_${table.card}')));
    await settle(tester, 6);
    await tester.tap(find.byKey(const Key('tower_take')));
    await settle(tester, 8);
    // The step is read once it is up in the language asked: the saved
    // language is read after the first frame (a cold run shows English for
    // a moment), so the new skill's name, which heads it, and its button are
    // waited for, in that language.
    final button = trFor(lang, 'tower_place_confirm').toLowerCase();
    bool buttonIn() => find
        .descendant(
            of: find.byType(TowerPlaceSkill),
            matching: find.byWidgetPredicate(
                (w) => w is Text && w.data?.toLowerCase() == button))
        .evaluate()
        .isNotEmpty;
    final name = skillDisplayName(table.skill, language: lang);
    String? textOf(String key) {
      final f = find.byKey(Key(key));
      return f.evaluate().isEmpty ? null : tester.widget<Text>(f).data;
    }

    for (var i = 0; i < 60; i++) {
      await settle(tester, 1);
      if (buttonIn() && textOf('tower_place_skill') == name) break;
    }
    await settle(tester, 4);
    expect(buttonIn(), isTrue,
        reason: 'the skill card taken waits for its face, in ${lang.name}');
    expect(textOf('tower_place_skill'), name);
    final waiting = await savedRun(tester);
    expect(towerPendingSkillOf(waiting, data), table.skill);
    return waiting;
  }

  // The whole step judged, slot by slot, each slot chosen in turn; then the
  // skill placed on [target] (chosen from the faces by [targetOf]) and the
  // Dice tab read. [expectHeld]: the checks on what the die must hold for
  // the case to be the one it says it is.
  Future<void> judge(
    WidgetTester tester,
    String label,
    TowerRun waiting,
    AppLanguage lang, {
    required void Function(List<_Truth> truth, List<Map<String, dynamic>> raw)
        expectHeld,
    required int Function(List<_Truth> truth, List<TowerSkillFace> offered)
        targetOf,
  }) async {
    final skill = towerPendingSkillOf(waiting, data)!;
    final hero = towerHeroOf(waiting, data);
    final die = hero.diceId;
    final raw = hero.ownedDice[die]!;
    final truth = fightFaces(waiting);
    expectHeld(truth, raw);
    expect(truth.any((t) => t.skill == null), isTrue,
        reason: '$label: the die has a plain face among its slots');
    expect(truth.any((t) => t.skill == skill), isFalse,
        reason: 'the new skill is on no face yet');
    final offered = towerSkillFacesOf(waiting, data);
    final open = [
      for (final f in offered)
        if (!f.locked) f.index,
    ];
    expect(open, isNotEmpty);
    String nameOf(String id) => skillDisplayName(id, language: lang);
    final onDie = {
      for (final t in truth)
        if (t.skill case final id?) id,
    };

    // One line a slot and place, with the slots chosen when it was seen.
    final wrong = <String, List<int>>{};
    void miss(int i, int sel, String place, Object shows, String want) =>
        (wrong['$label | slot ${i + 1} | $place | shows: $shows | '
                'the die holds: $want'] ??= [])
            .add(sel + 1);

    // Where the ring's faces stand, by the face chosen: a choice never moves
    // them under the thumb (QA's find of 26 December 2026: 30 px).
    final tops = <int, double>{};
    for (final sel in open) {
      await tester.ensureVisible(find.byKey(Key('tower_place_face_$sel')));
      await tester.tap(find.byKey(Key('tower_place_face_$sel')));
      await settle(tester, 2);
      tops[sel] = tester.getRect(slotOf(0)).top;

      // The wheel and the die, every slot.
      for (var i = 0; i < truth.length; i++) {
        final t = truth[i];
        final wheel = shownOf(slotOf(i));
        final dieGlyph = dieFace(i);
        // The chosen slot may preview the new skill there.
        bool ok(_Shown s) => s.names(t) || (i == sel && s.isSkill(skill));
        if (!ok(wheel)) miss(i, sel, 'wheel', wheel, _say(t));
        if (dieGlyph != null && !ok(dieGlyph)) {
          miss(i, sel, 'die', dieGlyph, _say(t));
        }
        // The wheel and the die agree: the same skill, or both plain.
        if (dieGlyph != null &&
            ok(wheel) != ok(dieGlyph) &&
            wheel.anySkill != dieGlyph.anySkill) {
          miss(i, sel, 'wheel against die', '$wheel / $dieGlyph', _say(t));
        }
      }

      // The strip, for the chosen slot.
      final t = truth[sel];
      final held = t.skill;
      final shownStrip = stripOf();
      final nothingLost =
          held == towerBlankSkillId || (t.open && held != bastionSlamSkillId);
      if (nothingLost != (shownStrip == null)) {
        miss(sel, sel, 'strip', shownStrip?.words ?? 'no strip',
            nothingLost ? 'nothing lost: no strip' : 'loses ${_say(t)}');
      }
      final strip =
          shownStrip ?? (before: _Shown(), after: _Shown(), words: '');
      if (shownStrip != null && !strip.after.isSkill(skill)) {
        miss(sel, sel, 'strip after icon', strip.after, 'new: $skill');
      }
      final words = strip.words;
      if (shownStrip == null) {
        // Judged above.
      } else if (held != null &&
          held != skill &&
          strip.before.hasSkill(skill)) {
        miss(sel, sel, 'strip before icon is the new skill\'s', strip.before,
            _say(t));
      }
      if (shownStrip == null) {
        // Judged above.
      } else if (held == null) {
        // A plain face: its number and kind, no skill named.
        if (!strip.before.names(t)) {
          miss(sel, sel, 'strip before icon', strip.before, _say(t));
        }
        if (!words.contains(t.value)) {
          miss(sel, sel, 'strip before name', words, _say(t));
        }
        for (final id in {...onDie, skill}) {
          if (words.contains(nameOf(id))) {
            miss(sel, sel, 'strip before name', words, _say(t));
          }
        }
      } else if (t.open) {
        // An open face: nothing is lost, no skill is "before".
        if (strip.before.anySkill && !strip.before.isSkill(held)) {
          miss(sel, sel, 'strip before icon', strip.before, _say(t));
        }
        for (final id in {...onDie, skill}) {
          if (words.contains(nameOf(id))) {
            miss(sel, sel, 'strip before name', words, 'open: nothing lost');
          }
        }
      } else {
        // A skill: its icon and its name, in the language played.
        if (!strip.before.names(t)) {
          miss(sel, sel, 'strip before icon', strip.before, _say(t));
        }
        if (!words.contains(nameOf(held))) {
          miss(sel, sel, 'strip before name', words,
              '${_say(t)} (${nameOf(held)})');
        }
        for (final id in {...onDie, skill}.difference({held})) {
          if (words.contains(nameOf(id))) {
            miss(sel, sel, 'strip before name', words, _say(t));
          }
        }
      }

      // The new skill is named on the step.
      final texts = stepTexts();
      if (!texts.any((x) => x.contains(nameOf(skill)))) {
        miss(sel, sel, 'new skill\'s name', texts, nameOf(skill));
      }
      // No English skill name on a French step.
      for (final id in {...onDie, skill}) {
        final english = skillDisplayName(id);
        if (nameOf(id) == english) continue;
        if (texts.any((x) => x.contains(english))) {
          miss(sel, sel, 'English name in ${lang.name}', english, nameOf(id));
        }
      }
      // The chosen face says the new skill's name under it.
      if (!shownOf(slotOf(sel)).texts.contains(nameOf(skill))) {
        miss(sel, sel, 'name under the chosen face', shownOf(slotOf(sel)),
            nameOf(skill));
      }
      // The one other way out, and what it costs.
      final keep = find.byKey(const Key('tower_place_keep'));
      expect(keep, findsOneWidget);
      expect(
          find.descendant(
              of: keep,
              matching: find.text(trFor(lang, 'tower_place_keep_note'))),
          findsOneWidget,
          reason: '$label: Keep my die says the new skill is lost');
    }
    final spread = tops.values.reduce(max) - tops.values.reduce(min);
    expect(spread, lessThan(1),
        reason: '$label: the faces move from one choice to the next: $tops');
    expect(wrong.keys, isEmpty,
        reason: 'The place-skill step names a face otherwise than the die '
            'holds it (new skill: $skill, die: $die).\n'
            'case | slot | where | shows | the die holds | seen with slot '
            'chosen\n'
            '${[
          for (final MapEntry(:key, :value) in wrong.entries)
            '$key | ${value.length == open.length ? 'any' : value.join(',')}',
        ].join('\n')}\n');

    // Placed on the chosen slot: the save and the Dice tab say what the step
    // showed (the new skill there, every other face as it was read).
    final target = targetOf(truth, offered);
    await tester.ensureVisible(find.byKey(Key('tower_place_face_$target')));
    await tester.tap(find.byKey(Key('tower_place_face_$target')));
    await settle(tester, 2);
    final shown = stripOf();
    await tester.ensureVisible(find.byKey(const Key('tower_place_confirm')));
    await tester.tap(find.byKey(const Key('tower_place_confirm')));
    await settle(tester, 30);
    expect(find.byKey(const Key('tower_place_skill')), findsNothing);
    final placed = await savedRun(tester);
    expect(
        placed.skillPlaced, towerPlaceSkill(waiting, data, target).skillPlaced);
    final record = TowerSkillPlacement.decode(placed.skillPlaced.last)!;
    expect((record.die, record.face, record.skill), (die, target, skill));
    // The skill the save lost is the one the strip said was lost.
    if (record.replaced.isNotEmpty) {
      expect(truth[target].skill, record.replaced);
      expect(shown, isNotNull, reason: '$label: lost without a word');
      expect(shown!.before.isSkill(record.replaced), isTrue,
          reason: '$label: the save lost ${record.replaced} on face '
              '${target + 1}, the strip showed ${shown.before}');
      expect(shown.words, contains(nameOf(record.replaced)));
    }
    final after = fightFaces(placed);
    expect(after[target].skill, skill);
    // On a bare page (the doors since round 2) the tabs are behind the bag.
    final diceTab = find.byKey(const Key('tower_bookmark_dice'));
    if (diceTab.evaluate().isEmpty) {
      await tester.tap(find.byKey(const Key('tower_fire_bag')));
      await settle(tester);
    }
    await tester.tap(diceTab);
    await settle(tester);
    expect(find.byKey(const Key('tower_bookmark_panel_dice')), findsOneWidget);
    // Bastion Slam stood on the face taken: the step said, before the choice
    // was made, which face it moves to, or that it is lost.
    int slamOf(List<_Truth> faces) =>
        faces.indexWhere((t) => t.skill == bastionSlamSkillId);
    final slamTo = slamOf(truth) == target ? slamOf(after) : -1;
    if (slamOf(truth) == target) {
      expect(shown?.words, contains(nameOf(bastionSlamSkillId)),
          reason: '$label: the Slam leaves face ${target + 1} without a word');
      if (slamTo >= 0) {
        expect(shown!.words, contains('face ${slamTo + 1}'),
            reason: '$label: the Slam moves to face ${slamTo + 1}');
      }
    } else {
      expect(slamOf(after), slamOf(truth), reason: '$label: the Slam moved');
    }
    final tab = <String>[];
    for (var i = 0; i < after.length; i++) {
      final disc = shownOf(find.byKey(Key('tower_die_face_$i')));
      // The Dice tab draws an open face with Heavy Blow's icon.
      if (!disc.names(after[i], openStar: false)) {
        tab.add('face ${i + 1}: the Dice tab shows $disc, the fight rolls '
            '${_say(after[i])}');
      }
      // A face the placement left alone is what the step was judged against,
      // but for a Carver's Slam put off its face (below).
      if (i != target && i != slamTo && after[i].skill != truth[i].skill) {
        tab.add('face ${i + 1} changed with the placement on face '
            '${target + 1}: ${_say(truth[i])} became ${_say(after[i])}');
      }
    }
    expect(tab, isEmpty,
        reason: '$label: after "Place it here" on face ${target + 1}, the '
            'Dice tab and the step disagree');
  }

  // The last Attack face offered that is not the bot's pick; from rules 28
  // a mage's one Attack is its Empty Face, so then its last numbered face
  // (v2.10.487).
  int lastAttack(List<_Truth> truth, List<TowerSkillFace> offered) {
    final numbered = [
      for (final f in offered)
        if (!f.locked && !f.recommended && f.kind == TowerSkillFaceKind.number)
          f,
    ];
    return (numbered.where((f) => f.type == 'Attack').lastOrNull ??
            numbered.last)
        .index;
  }

  // (a) and (c): the first skill card of a climb. The die holds the
  // calling's and the people's own skills on its technique faces, plain
  // Attack and Defend faces, and (a fighter's die) one open face.
  Future<void> first(
      WidgetTester tester, String calling, int seed, AppLanguage lang,
      {bool onSlam = false}) async {
    final table = tableOf(calling, seed);
    final waiting = await reachStep(tester, table, lang);
    expect(waiting.skillPlaced, isEmpty);
    await judge(
        tester, '$calling $seed ${lang.name}, first skill', waiting, lang,
        expectHeld: (truth, raw) {
      expect(truth.where((t) => t.skill != null && !t.open).length,
          greaterThanOrEqualTo(2),
          reason: 'the $calling starts with its own skills on the die');
      if (onSlam) {
        expect(truth.map((t) => t.skill), contains(bastionSlamSkillId),
            reason: 'the Slam is on the die of floor ${waiting.floor}');
      }
    },
        targetOf: onSlam
            ? (truth, _) =>
                truth.indexWhere((t) => t.skill == bastionSlamSkillId)
            : lastAttack);
  }

  // (b): the second skill card, the first one placed by the player on a
  // numbered face: that slot's raw face is an Attack, its true face a skill
  // (the user's case).
  Future<void> second(
      WidgetTester tester, String calling, int seed, AppLanguage lang) async {
    // The first card, placed through the real step on an Attack face.
    final one = tableOf(calling, seed);
    final waitingOne = await reachStep(tester, one, lang);
    final spot =
        lastAttack(fightFaces(waitingOne), towerSkillFacesOf(waitingOne, data));
    await tester.tap(find.byKey(Key('tower_place_face_$spot')));
    await settle(tester, 2);
    await tester.tap(find.byKey(const Key('tower_place_confirm')));
    await settle(tester, 30);
    final kept = (await savedRun(tester)).skillPlaced;
    expect(kept, towerPlaceSkill(waitingOne, data, spot).skillPlaced);
    expect(
        kept.single,
        '${towerHeroOf(waitingOne, data).diceId}|$spot|'
        '${one.skill}|');

    // The climb's next skill table (the bot took that same first card and
    // put it on its own pick): the record the step saved stands in.
    final two = tableOf(calling, seed, nth: 2);
    expect(towerSkillCardsOf(two.run), [one.skill],
        reason: 'the bot took the same first card: pick another seed');
    expect(two.run.skillPlaced, hasLength(1));
    expect(TowerSkillPlacement.decode(two.run.skillPlaced.single)!.skill,
        one.skill);
    final table = _Table(two.run.copyWith(skillPlaced: kept), two.card);
    rootBundle.clear();
    InkSprites.reset();
    final waiting = await reachStep(tester, table, lang);
    expect(waiting.skillPlaced, kept);
    await judge(
        tester, '$calling $seed ${lang.name}, second skill', waiting, lang,
        expectHeld: (truth, raw) {
          expect(raw[spot]['type'],
              isIn(const ['Attack', 'Defend', 'Heal', 'Mana']),
              reason: 'face ${spot + 1} is a numbered face');
          expect(truth[spot].skill, one.skill,
              reason: 'face ${spot + 1} is an Attack that rolls ${one.skill}');
        },
        // On the face that carries the first skill: it is lost, and said so.
        targetOf: (_, __) => spot);
  }

  testWidgets(
      'a rogue\'s first skill: every slot of the step names the face the '
      'die holds (wheel, die, strip), in English',
      (tester) => first(tester, 'rogue', 3, AppLanguage.en));

  testWidgets(
      'a warrior\'s first skill: every slot of the step names the face the '
      'die holds (wheel, die, strip), in French',
      (tester) => first(tester, 'warrior', 1, AppLanguage.fr));

  testWidgets(
      'a warrior\'s first skill set on Bastion Slam\'s face: the step says '
      'where the Slam goes, or that it is lost, in English',
      (tester) => first(tester, 'warrior', 1, AppLanguage.en, onSlam: true));

  testWidgets(
      'a rogue\'s second skill, the first set on an Attack face: that slot '
      'names the skill on the wheel, the die and the strip, in English',
      (tester) => second(tester, 'rogue', 1, AppLanguage.en));

  testWidgets(
      'a mage\'s second skill, the first set on an Attack face: that slot '
      'names the skill on the wheel, the die and the strip, in French',
      (tester) => second(tester, 'mage', 2, AppLanguage.fr));
}
