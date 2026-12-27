// The hands of a test on the page of a fight: what a player does there, page
// by page. Today's page finds its buttons by the words a player reads; the
// new one (UX-2's, lib/screens/fight/fight_simple.dart) has signs and
// gestures in their place. A test asks [FightPageDriver.of] and reads the
// fight's events and snapshot, never a widget: when a gesture changes, this
// file is the only one to change with it (docs/qa/fight-page-cases.md).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

/// The widgets whose key is a string that passes [test].
Finder keyed(bool Function(String key) test) => find.byWidgetPredicate(
      (w) => switch (w.key) {
        ValueKey<String>(:final value) => test(value),
        _ => false,
      },
    );

/// The control keyed [key] when a tap on it would do something.
Finder? _live(String key) {
  final f = keyed((k) => k == key).hitTestable();
  if (f.evaluate().isEmpty) return null;
  final w = f.evaluate().first.widget;
  return w is GestureDetector && w.onTap == null ? null : f;
}

bool get _swipePage =>
    keyed((k) => k == 'colossus_dice_zone').evaluate().isNotEmpty;

/// The Tower's page has its buttons written; the giants' has only signs.
bool get _written => find
    .descendant(
      of: keyed((k) => k == 'colossus_dice_zone'),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    )
    .evaluate()
    .isNotEmpty;

bool get _swipeTaken => find
    .ancestor(
      of: keyed((k) => k == 'colossus_dice_zone'),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.customSemanticsActions?.isNotEmpty ?? false),
      ),
    )
    .evaluate()
    .isNotEmpty;

/// Whether the page offers what today's button [words] does ("Roll Dice",
/// "Reroll (2)", "Confirm"), said in other ways on a page without buttons;
/// null when today's page is up: its words are on the screen. [now] asks for
/// a press to be taken, not only for the sign to be there.
bool? fightPageOffers(String words, {bool now = true}) {
  if (!_swipePage) return null;
  if (_written) {
    // Reroll and Confirm stand there greyed while the die tumbles.
    final button = find.ancestor(
      of: find.textContaining(words),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    if (button.evaluate().isEmpty) {
      return words == 'Confirm' ||
              words.startsWith('Reroll') ||
              words.startsWith('Roll Dice')
          ? false
          : null;
    }
    return (!now && words.startsWith('Roll')) ||
        (button.evaluate().first.widget as ButtonStyleButton).enabled;
  }
  final roll = words.startsWith('Roll Dice'),
      reroll = words.startsWith('Reroll');
  if (words == 'Confirm') return _swipeTaken;
  if (!roll && !reroll) return null;
  final key = roll ? 'colossus_roll' : 'colossus_reroll';
  if (now && _live(key) == null) return false;
  return find
      .ancestor(
        of: keyed((k) => k == key),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.label ?? '').startsWith(words),
        ),
      )
      .evaluate()
      .isNotEmpty;
}

/// How a fight ends, whatever the page: watched from before it begins.
class FightEnd {
  FightEnd(this.tester) {
    final sub = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp).first),
    ).read(fightEventsProvider).ended.listen((e) => won = e.won);
    addTearDown(sub.cancel);
  }
  final WidgetTester tester;

  /// Null while the fight lasts.
  bool? won;

  /// Out of a won fight as the page lets the player out: by its button once
  /// it takes a tap, or by itself where there is none. False if it never does.
  /// [meanwhile] answers what a test expects to be asked on the way.
  Future<bool> leave({Future<void> Function()? meanwhile}) async {
    for (var i = 0; i < 240; i++) {
      if (find.byType(FightScreen).evaluate().isEmpty) return true;
      final button = find.ancestor(
        of: find.textContaining('Victory! Return'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      if (button.evaluate().isNotEmpty &&
          tester.widget<ButtonStyleButton>(button.first).enabled) {
        await tester.tap(button.first);
        await tester.pump();
        return true;
      }
      await meanwhile?.call();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 250));
    }
    return false;
  }
}

abstract class FightPageDriver {
  FightPageDriver(this.tester, this.lang);
  final WidgetTester tester;
  final AppLanguage lang;

  /// The hands for whatever page is on the screen, asked again at each use:
  /// the page before the fight is the same for both.
  static FightPageDriver of(
    WidgetTester tester, [
    AppLanguage lang = AppLanguage.en,
  ]) =>
      _swipePage
          ? _written
              ? SceneFightPage(tester, lang)
              : SwipeFightPage(tester, lang)
          : TodayFightPage(tester, lang);

  bool get canRoll;
  bool get canReroll;
  bool get canConfirm;

  /// Where Roll stands, greyed, while the blows play: a tap there hurries
  /// them too.
  Finder get greyedRoll;

  /// Each does it as a player would and says whether it was there to do.
  Future<bool> roll();
  Future<bool> reroll();
  Future<bool> confirm();
  Future<bool> keepDie();
  Future<bool> aimAt(int foe);
  Future<bool> potion();

  /// One press to get on with a fight: Enter Battle, else Confirm, else Roll;
  /// false when none of them takes one now.
  Future<bool> playOn() async =>
      await enter() || await confirm() || await roll();

  /// Whether [ready] comes true within a foes' turn (20 s of the fight): the
  /// page itself may change while it waits, so it is asked for at each step.
  static Future<bool> wait(
    WidgetTester tester,
    bool Function(FightPageDriver page) ready,
  ) async {
    for (var i = 0; i < 200; i++) {
      if (ready(of(tester))) return true;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    return false;
  }

  /// Presses what today's button [words] does.
  Future<bool> say(String words) => switch (words) {
        'Confirm' => confirm(),
        final w when w.startsWith('Roll') => roll(),
        final w when w.startsWith('Reroll') => reroll(),
        _ => throw ArgumentError(words),
      };

  Future<bool> press(Finder? f) async {
    if (f == null || f.evaluate().isEmpty) return false;
    await tester.tap(f.first, warnIfMissed: false);
    await tester.pump();
    return true;
  }

  /// [f] when a tap on it, or on the control inside it, does something now.
  Finder? live(Finder f) {
    if (f.evaluate().isEmpty) return null;
    for (final e in find
        .descendant(
          of: f.first,
          matching: find.byWidgetPredicate(
            (w) => w is InkWell || w is GestureDetector,
          ),
          matchRoot: true,
        )
        .hitTestable()
        .evaluate()) {
      final w = e.widget;
      if (w is InkWell && w.onTap != null) return f;
      if (w is GestureDetector && w.onTap != null) return f;
    }
    return null;
  }

  /// The foes' turn is on: they throw, or one of them acts.
  bool get foesTurn => keyed(
        (k) =>
            k == 'foe_dice_tray' ||
            k == 'foe_turn_banner' ||
            k == 'simple_foe_turn' ||
            k.startsWith('foe_die_acting_'),
      ).evaluate().isNotEmpty;

  /// Every "n / max" health line, in order: written, or spoken where the page
  /// draws a bar with one figure.
  List<String> healthLines() {
    final line = RegExp(r'^\d+ / \d+$');
    final written = [
      for (final w in tester.widgetList<Text>(find.byType(Text)))
        if (line.hasMatch(w.data ?? '')) w.data!,
    ];
    if (written.isNotEmpty) return written;
    return [
      for (final w in tester.widgetList<Semantics>(find.byType(Semantics)))
        if (line.hasMatch(w.properties.label ?? '')) w.properties.label!,
    ];
  }

  /// The page before the fight, when there is one. Its button may lie under
  /// the fold: scrolled to, as a player would.
  Future<bool> enter() async {
    final f = find.text(trFor(lang, 'enter_battle_button'));
    if (f.evaluate().isEmpty) return false;
    await tester.ensureVisible(f.first);
    await tester.pump(const Duration(milliseconds: 100));
    return press(f);
  }

  /// Casts the first spell the list offers; false when there is none.
  Future<bool> spell() async {
    if (!await press(live(keyed((k) => k == 'spells_button')))) return false;
    await tester.pump(const Duration(milliseconds: 400));
    // The first that can be paid for: a row that cannot leaves the list up.
    final rows = keyed((k) => k.startsWith('spell_row_'));
    final offered = rows.evaluate().length;
    for (var i = 0; i < offered && rows.evaluate().length > i; i++) {
      await press(rows.at(i));
      await tester.pump(const Duration(milliseconds: 400));
      if (rows.evaluate().isEmpty) break;
    }
    if (rows.evaluate().isNotEmpty || offered == 0) {
      await tester.tapAt(const Offset(5, 5)); // The list, closed again.
      await tester.pump(const Duration(milliseconds: 400));
      return false;
    }
    // Its target, when it asks: the first foe named.
    final sheet = find.textContaining(trFor(lang, 'choose_target_title'));
    if (sheet.evaluate().isNotEmpty) {
      await press(
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(ListTile),
            )
            .hitTestable(),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
    return true;
  }

  /// The Carver's first art.
  Future<bool> art() => press(
        live(
            keyed((k) => k.startsWith('fury_chip_') && k != 'fury_chip_sheet')),
      );

  /// Closes a sheet or a dialog left open over the fight.
  Future<void> closeSheet() async {
    final open = find.byWidgetPredicate(
      (w) =>
          w is Dialog || w is BottomSheet || w.key == const Key('strip_sheet'),
    );
    for (var i = 0; i < 3 && open.evaluate().isNotEmpty; i++) {
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pump(const Duration(milliseconds: 600));
    }
  }

  /// A tap on the scene while something plays: hurries it. Only on the layer
  /// that takes it (both pages have the same): elsewhere it opens a sheet.
  Future<bool> hurry() => press(
        keyed(
          (k) =>
              k == 'tower_tap_skip' ||
              k == 'foe_turn_skip' ||
              k == 'foe_dice_tray' ||
              k == 'colossus_foe_tap',
        ).hitTestable(),
      );

  /// Everything the page says now: its words, tooltips and spoken labels.
  Set<String> said() => {
        for (final w in tester.widgetList(
          find.byWidgetPredicate(
            (w) => w is Text || w is Tooltip || w is Semantics,
          ),
        ))
          ...switch (w) {
            Text(:final data, :final textSpan) => [
                data ?? textSpan?.toPlainText() ?? '',
              ],
            Tooltip(:final message) => [message ?? ''],
            Semantics(:final properties) => [
                properties.label ?? '',
                properties.value ?? '',
              ],
            _ => const <String>[],
          },
      }..remove('');
}

/// The page of 2026: buttons with words under the board.
class TodayFightPage extends FightPageDriver {
  TodayFightPage(super.tester, super.lang);

  /// A button that says [key]'s words and can be pressed now; null if none.
  Finder? _button(String key) {
    final words = trFor(lang, key);
    for (final e in find.byType(Text).hitTestable().evaluate()) {
      final said = (e.widget as Text).data ?? '';
      if (said != words && !said.startsWith('$words (')) continue;
      final text = find.byWidget(e.widget);
      final button = find.ancestor(
        of: text,
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      if (button.evaluate().isEmpty) continue;
      if (tester.widget<ButtonStyleButton>(button.first).enabled) return text;
    }
    return null;
  }

  @override
  bool get canRoll => _button('roll_dice_button') != null;
  @override
  bool get canReroll => _button('reroll_button') != null;
  @override
  bool get canConfirm => _button('confirm_roll_button') != null;

  @override
  Finder get greyedRoll => keyed((k) => k == 'fight_grey_row');

  @override
  Future<bool> roll() => press(_button('roll_dice_button'));
  @override
  Future<bool> reroll() => press(_button('reroll_button'));
  @override
  Future<bool> confirm() => press(_button('confirm_roll_button'));

  /// A tap picks the die, a second one keeps it.
  @override
  Future<bool> keepDie() async {
    final die = keyed((k) => k == 'die_tile_player');
    if (!await press(die)) return false;
    await tester.pump(const Duration(milliseconds: 350));
    return press(die);
  }

  /// The die picked, then a tap by the foe's name, clear of its marks and its
  /// die, which open sheets of their own. With nothing to aim, the foe's
  /// sheet opens: closed again.
  @override
  Future<bool> aimAt(int foe) async {
    // By its own key: a page may take a fallen foe's plate away.
    final plate = keyed((k) => k == 'enemy_slot_enemy_$foe');
    if (plate.evaluate().isEmpty) return false;
    await press(keyed((k) => k == 'die_tile_player'));
    await tester.pump(const Duration(milliseconds: 350));
    final at = tester.getRect(plate);
    await tester.tapAt(Offset(at.center.dx, at.top + 10));
    await tester.pump(const Duration(milliseconds: 400));
    await closeSheet();
    return true;
  }

  @override
  Future<bool> potion() {
    final words = trFor(lang, 'potion_button_prefix');
    return press(
      live(
        find.byWidgetPredicate(
          (w) => w is Tooltip && (w.message ?? '').startsWith(words),
        ),
      ),
    );
  }
}

/// UX-2's page (2.10.46x): the die is the Roll button, a swipe up confirms,
/// a tick keeps, a tap on a foe's figure aims. The giants' page shares it.
class SwipeFightPage extends FightPageDriver {
  SwipeFightPage(super.tester, super.lang);

  @override
  bool get canRoll => _live('colossus_roll') != null;
  @override
  bool get canReroll => _live('colossus_reroll') != null;

  /// The page says it itself: the swipe's twin for those who cannot swipe is
  /// there exactly while the swipe is taken.
  @override
  bool get canConfirm => _swipeTaken;

  @override
  Finder get greyedRoll => keyed((k) => k == 'colossus_dice_zone');

  @override
  Future<bool> roll() => press(_live('colossus_roll'));
  @override
  Future<bool> reroll() => press(_live('colossus_reroll'));

  @override
  Future<bool> confirm() async {
    final zone = keyed((k) => k == 'colossus_dice_zone');
    if (!canConfirm) return false;
    // The giants' page, version B (24 Dec 2026): the tick throws at once.
    final tick = _live('colossus_keep');
    if (tick != null) return press(tick);
    // Beside the die: one begun on the die itself is taken by its drag (told
    // to UX-2 on 24 December 2026; the check has a case for it).
    final at = tester.getRect(zone);
    await tester.flingFrom(
      Offset(at.left + 24, at.center.dy),
      const Offset(0, -120),
      1200,
    );
    await tester.pump();
    return true;
  }

  @override
  Future<bool> keepDie() => press(_live('colossus_keep'));

  @override
  Future<bool> aimAt(int foe) async {
    final foes = keyed(
      (k) =>
          k.startsWith('simple_foe_') &&
          !k.startsWith('simple_foe_sheet_') &&
          k != 'simple_foe_turn',
    );
    if (foes.evaluate().length <= foe) return false;
    // A die is picked first, then the foe.
    await press(keyed((k) => k == 'die_tile_player'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(foes.at(foe), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 400));
    await closeSheet();
    return true;
  }

  @override
  Future<bool> potion() =>
      press(_live('simple_potion') ?? _live('colossus_potion'));
}

/// The Tower's and the Descent's page (December 2026, UX-2 and UX-3): the
/// buttons are written as on today's, the fighters stand on a scene with
/// their plates (`enemy_slot_<foe>`), the potions are rings.
class SceneFightPage extends TodayFightPage {
  SceneFightPage(super.tester, super.lang);

  @override
  Finder get greyedRoll => keyed((k) => k == 'colossus_dice_zone');

  /// A tap on the foe's figure aims the die; its plate has signs that speak
  /// when they are tapped, and may stand partly above a short screen.
  @override
  Future<bool> aimAt(int foe) async {
    final figure = keyed((k) => k == 'simple_foe_enemy_$foe');
    if (figure.evaluate().isEmpty) return super.aimAt(foe);
    await press(figure);
    await tester.pump(const Duration(milliseconds: 400));
    await closeSheet();
    return true;
  }

  /// The first tap says what the potion gives, the second drinks it.
  @override
  Future<bool> potion() async {
    if (!await press(_live('simple_potion'))) return false;
    if (keyed((k) => k == 'simple_potion_hint').evaluate().isEmpty) return true;
    return press(_live('simple_potion'));
  }

  /// A plate writes "23/23", and "23", an arrow and "18" while a blow is on
  /// its way.
  @override
  List<String> healthLines() => [
        for (final e in keyed((k) => k == 'fight_plate_hp').evaluate())
          _line(e),
      ];

  String _line(Element number) {
    Row? around;
    number.visitAncestorElements((e) {
      if (e.widget case final Row row) around = row;
      return around == null && e.widget is! Wrap && e.widget is! Column;
    });
    final parts = around?.children ?? const <Widget>[];
    final texts = [
      if (parts.any((w) => w is Icon && w.icon == Icons.arrow_forward))
        for (final w in parts)
          if (w is Text) w.data ?? '',
    ];
    return texts.length > 1
        ? texts.join(' -> ')
        : (number.widget as Text).data ?? '';
  }
}
