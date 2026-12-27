// QA guards for the December 2026 review's screen bugs, fixed by UX-3
// (docs/reviews/tower-december-2026.md): each test plays the case of one
// issue on the real app and fails on the version before its fix.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show descentOverride;
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart'
    show towerNudgeOn;
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_entry_door.dart'
    show towerEntryPlays;
import 'package:narrative_data_app/screens/tower/tower_marks_shop.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_store_menu.dart';
import 'package:narrative_data_app/widgets/ability_radar.dart'
    show abilityAbbrevKey;

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

const _phone = Size(384, 832);

Finder _key(String k) => find.byKey(Key(k));

Future<Rig152> _open(WidgetTester tester, TowerRun run) async {
  final rig = Rig152(tester, '', AppLanguage.en);
  await rig.boot(runPrefs152(run), size: _phone, fightSeed: 7);
  await rig.openTower();
  await rig.settle(16);
  return rig;
}

/// [body] on a page of its own over [rig]'s app, its providers kept.
Future<void> _page(Rig152 rig, Widget body) async {
  rig.tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(MaterialPageRoute<void>(builder: (_) => Scaffold(body: body)));
  await rig.settle(10);
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets(
    '#1833: while the door opens, the unseen Go down does not turn the '
    'climb into a Descent',
    (tester) async {
      towerEntryPlays = descentOverride = true;
      addTearDown(() {
        towerEntryPlays = false;
        descentOverride = null;
      });
      final rig = Rig152(tester, '', AppLanguage.en);
      await rig.boot({
        towerMarksPrefsKey: jsonEncode(
          const TowerProgress(
            runs: 9,
            wins: 1,
            bestFloor: 30,
            heatWon: 0,
          ).toJson(),
        ),
      }, size: _phone);
      await rig.tapKey('menu_tower');
      final down = _key('tower_descent');
      expect(
        down,
        findsOneWidget,
        reason: 'the Descent is open to this player',
      );
      expect(down.hitTestable(), findsOneWidget);
      await tester.tap(_key('tower_climb'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(down, findsOneWidget, reason: 'the door is still opening');
      expect(
        down.hitTestable(),
        findsNothing,
        reason: 'the hidden button still answers a tap',
      );
      await rig.settle(30);
    },
  );

  testWidgets('#1807: Back in the perk picker keeps the perk worn', (
    tester,
  ) async {
    final rig = Rig152(tester, '', AppLanguage.en);
    await rig.boot({
      towerMarksPrefsKey: jsonEncode(
        const TowerProgress(
          runs: 9,
          wins: 1,
          bestFloor: 30,
          perks: {towerPerkFourthCard, towerPerkPurse},
          worn: [towerPerkFourthCard],
        ).toJson(),
      ),
    }, size: _phone);
    rig.container.read(towerProvider);
    await rig.settle(6);
    await _page(rig, const TowerDoorPerks());
    List<String> worn() =>
        rig.container.read(towerProvider).value!.progress.wornPerks;
    expect(worn(), [towerPerkFourthCard]);
    await tester.tap(
      find.descendant(
        of: find.byType(TowerDoorPerks),
        matching: find.byType(InkWell),
      ),
    );
    await rig.settle(6);
    expect(_key('tower_door_pick_title'), findsOneWidget);
    await tester.tap(_key('tower_door_pick_none'));
    await rig.settle(6);
    expect(worn(), [towerPerkFourthCard]);
  });

  testWidgets(
    "#1806: the Stranger's rare ware never prints a raw key to a hero who "
    'holds a rule card',
    (tester) async {
      for (final lang in AppLanguage.values) {
        final rig = Rig152(tester, '', lang);
        await rig.boot({}, size: _phone);
        await _page(
          rig,
          const TowerStoreMenu(
            wallet: 50,
            goods: [
              TowerStoreGood(
                kind: TowerStoreGoodKind.rareCard,
                id: 'rare',
                price: 12,
                amount: 1,
                soldOut: false,
                affordable: false,
              ),
            ],
          ),
        );
        await tester.tap(_key('tower_good_rare'));
        await rig.settle(6);
        expect(_key('tower_good_dialog_rare'), findsOneWidget);
        expect(find.textContaining('null'), findsNothing, reason: '$lang');
        expect(find.textContaining('tower_'), findsNothing, reason: '$lang');
        // A full purse is never told it is empty.
        expect(
          find.textContaining(trFor(lang, 'tower_merchant_poor')),
          findsNothing,
        );
        await tester.pumpWidget(const SizedBox());
        await rig.settle(2);
      }
    },
  );

  testWidgets("#1819: after Banish, each card shows its own stat", (
    tester,
  ) async {
    // A table whose cards 0 and 1 raise different stats.
    TowerRun? table;
    for (var seed = 1; seed < 200 && table == null; seed++) {
      final r = climb152(seed, calling: 'warrior').copyWith(floor: 3);
      final base = r.copyWith(
        health: towerHeroOf(r, data152).maxHealth,
        status: TowerStatus.choosing,
        table: TowerTableKind.levelUp,
        coins: 40,
        offer: const [],
      );
      for (var p = 0; p < 3 && table == null; p++) {
        final t = towerOpenPouch(base, data152, p);
        final n = [for (final c in t.offer) _nudge(t, c)];
        if (n.length > 1 &&
            n[0] != null &&
            n[1] != null &&
            n[0] != n[1] &&
            towerCanBanish(t, 0)) {
          table = t;
        }
      }
    }
    expect(table, isNotNull, reason: 'no table with two stats in 200 seeds');
    final rig = await _open(tester, table!);
    String chip(String stat) =>
        '+1 ${trFor(AppLanguage.en, abilityAbbrevKey(stat))}';
    final gone = _nudge(table, table.offer[0])!;
    expect(find.textContaining(chip(gone)), findsWidgets);
    await tester.runAsync(
      () => rig.container.read(towerProvider.notifier).banish(0),
    );
    await rig.settle(12);
    final left = rig.container.read(towerProvider).value!.run!;
    expect(left.offer.length, table.offer.length - 1);
    final want = {
      for (final c in left.offer)
        if (_nudge(left, c) case final s?) s,
    };
    for (final s in want) {
      expect(find.textContaining(chip(s)), findsWidgets, reason: s);
    }
    if (!want.contains(gone)) {
      expect(
        find.textContaining(chip(gone)),
        findsNothing,
        reason: 'the banished card raised $gone, no card left does',
      );
    }
  });

  testWidgets(
    '#1818: a boon bought by the fire waits for its pick, with no fight '
    "flag over it",
    (tester) async {
      towerBonfireOn = true;
      addTearDown(() => towerBonfireOn = false);
      final at = climb152(5).copyWith(floor: 11, store: 10, coins: 40);
      final bought = towerBuy(at, data152, 'boon');
      expect(bought.stallOffer, hasLength(3));
      final rig = await _open(tester, bought);
      await rig.settle(20);
      expect(_key('tower_card_1'), findsOneWidget, reason: 'the three cards');
      expect(_key('tower_foe_banner'), findsNothing);
      expect(
        rig.container.read(towerProvider).value!.run!.stallOffer,
        hasLength(3),
      );
    },
  );

  testWidgets(
    '#1803: the clan line on a gift says what the clan really moves by',
    (tester) async {
      TowerRun? table;
      var card = -1;
      for (var seed = 1; seed < 100 && table == null; seed++) {
        final r = climb152(seed).copyWith(floor: 3);
        final base = r.copyWith(
          health: towerHeroOf(r, data152).maxHealth,
          status: TowerStatus.choosing,
          table: TowerTableKind.levelUp,
          offer: const [],
        );
        final t = towerOpenPouch(base, data152, 0);
        card = t.offer.indexWhere(
          (c) => c.kind == TowerRewardKind.skill && c.clan.isNotEmpty,
        );
        if (card >= 0) table = t;
      }
      final run = table!;
      final clan = run.offer[card].clan;
      final before = towerOathStandingOf(run, data152)[clan] ?? 0;
      final after =
          towerOathStandingOf(towerPick(run, data152, card), data152)[clan] ??
              0;
      final moved = after - before;
      expect(moved, greaterThan(0));
      final rig = await _open(tester, run);
      await tester.tap(_key('tower_card_$card'), warnIfMissed: false);
      await rig.settle(10);
      // The clan's own move is on the card in hand, after its pips ("+n",
      // 2.10.520: one place only, the face; the line under the hand went).
      expect(
        find.descendant(
          of: _key('tower_card_$card'),
          matching: find.byKey(const Key('tower_oath_gain')),
        ),
        findsOneWidget,
        reason: 'the clan\'s move is on the card',
      );
      expect(
        find.descendant(
          of: _key('tower_card_$card'),
          matching: find.text('+$moved'),
        ),
        findsOneWidget,
        reason: 'what the clan really moves by',
      );
    },
  );
}

String? _nudge(TowerRun run, TowerReward card) =>
    card.kind == TowerRewardKind.skill || card.kind == TowerRewardKind.rankUp
        ? towerNudgeOn(towerHeroOf(run, data152), card, data152,
            rules: run.rules)
        : null;
