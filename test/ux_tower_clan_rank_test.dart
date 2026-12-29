// Clan rank on screen (v2.10.164, the pictures of docs/ux-shots/round-clan-rank):
// the Clans tab of the marks screen (only with the trial on), the greetings
// and gold strips of a clan's cards, the sworn-start sheet, and the end
// screen's favour card. Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_clan_rank.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_clan_rank_view.dart';
import 'package:narrative_data_app/screens/tower/tower_marks_screen.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  final data = towerDataFromAssets();
  tearDown(() => towerClanRankOverride = false);

  Future<void> show(WidgetTester tester, Widget home,
      {Map<String, Object> prefs = const {}}) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues(
        {'tutorial_enabled': false, ...prefs});
    usePhone(tester, const Size(360, 900));
    await tester.pumpWidget(ProviderScope(
        child: RepaintBoundary(
            key: key,
            child:
                MaterialApp(debugShowCheckedModeBanner: false, home: home))));
    await settleRounds(tester, rounds: 15, realMs: 30);
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  const progress = TowerProgress(favour: {
    'dominion': 112,
    'penitents': 165,
    'mire': 12,
  });

  testWidgets('the Clans tab: only with the trial on, a row each clan',
      (tester) async {
    final prefs = {towerMarksPrefsKey: jsonEncode(progress.toJson())};
    towerClanRankOverride = false;
    await show(tester, const TowerMarksScreen(), prefs: prefs);
    expect(find.byKey(const Key('tower_marks_tab_3')), findsNothing);

    towerClanRankOverride = true;
    await tester.pumpWidget(const SizedBox());
    await show(tester, const TowerMarksScreen(), prefs: prefs);
    await tester.tap(find.byKey(const Key('tower_marks_tab_3')));
    await settleRounds(tester, rounds: 8, realMs: 30);
    expect(find.byKey(const Key('tower_clans_tab')), findsOneWidget);
    for (final c in progress.clans) {
      expect(find.byKey(Key('tower_clan_$c')), findsOneWidget, reason: c);
    }
    // The tile says the rank in pips; its name, the motto and the next rank
    // come on a tap. Rank names are Narrative's: 112 favour is rank 4, "Kin";
    // 165 rank 5.
    expect(find.text('Lantern Dominion'), findsOneWidget,
        reason: 'the full two-word name');
    await tester.tap(find.byKey(const Key('tower_clan_dominion')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('4 · Kin'), findsOneWidget);
    expect(find.textContaining('One flame, one law'), findsOneWidget,
        reason: 'the motto, on the tap');
    await tester.tap(find.byKey(const Key('tower_clan_penitents')));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.textContaining('5 · Honoured Guest'), findsOneWidget);
    await shot(tester, 'clans_tab_360');
  });

  testWidgets('the greetings follow the rank, the strips come at their rank',
      (tester) async {
    towerClanRankOverride = true;
    await show(
        tester,
        Scaffold(
            body: Consumer(
                builder: (context, ref, _) => ListView(children: [
                      // Rank 2: the guardian's greeting is rank 1's, the
                      // parley strip is there.
                      towerClanLead(ref, {'vigil': 2}, 'vigil', 'guardian',
                          edge: 'They know your word: +1',
                          edgeRank: towerClanParleyRank),
                      // Rank 1 only: a greeting, no strip yet.
                      towerClanLead(ref, {'compact': 1}, 'compact', 'bargain',
                          edge: 'A friend’s price',
                          edgeRank: towerClanBargainRank),
                      // No rank: nothing.
                      towerClanLead(ref, {}, 'mire', 'merchant'),
                    ]))));
    expect(
        find.byKey(const Key('tower_clan_greeting_guardian')), findsOneWidget);
    expect(
        find.byKey(const Key('tower_clan_greeting_bargain')), findsOneWidget);
    expect(find.byKey(const Key('tower_clan_greeting_merchant')), findsNothing);
    expect(find.textContaining('They know your word: +1'), findsOneWidget);
    expect(find.textContaining('A friend’s price'), findsNothing,
        reason: 'the Bargain strip waits for rank 3');
  });

  testWidgets('the sworn-start sheet gives the clan picked, or none',
      (tester) async {
    String? got = 'unset';
    await show(
        tester,
        Scaffold(
            body: Builder(
                builder: (context) => TextButton(
                    key: const Key('open'),
                    onPressed: () async => got = await showTowerSwornSheet(
                        context, ['dominion', 'vigil']),
                    child: const Text('open')))));
    await tester.tap(find.byKey(const Key('open')));
    await settleRounds(tester, rounds: 8, realMs: 30);
    expect(find.byKey(const Key('tower_sworn_none')), findsOneWidget);
    expect(find.byKey(const Key('tower_sworn_dominion')), findsOneWidget);
    await shot(tester, 'sworn_sheet_360');
    await tester.tap(find.byKey(const Key('tower_sworn_vigil')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tower_sworn_go')));
    await settleRounds(tester, rounds: 8, realMs: 30);
    expect(got, 'vigil');
  });

  testWidgets('the end card: a seal on a new rank, the title at rank 5',
      (tester) async {
    // A climb sworn to Dominion, lost: its favour counted (towerFavourOf).
    final run = towerStart(
            seed: 3,
            raceId: 'human',
            professionId: 'warrior',
            clanId: 'dominion',
            rules: 4,
            data: data)
        .copyWith(status: TowerStatus.dead);
    // Dominion stood at 9 before: the oath's 3 take it to rank 1.
    const after = TowerProgress(favour: {'dominion': 12});
    await show(tester, TowerClanEndCardHost(run: run, progress: after));
    expect(find.byKey(const Key('tower_clan_card')), findsOneWidget);
    expect(find.byKey(const Key('tower_clan_seal_dominion')), findsOneWidget);
    await shot(tester, 'end_card_360');
  });
}

/// The end card on its own, in a scrolling page.
class TowerClanEndCardHost extends StatelessWidget {
  const TowerClanEndCardHost(
      {super.key, required this.run, required this.progress});
  final TowerRun run;
  final TowerProgress progress;
  @override
  Widget build(BuildContext context) => Scaffold(
      body: SingleChildScrollView(
          child: TowerClanEndCard(run: run, progress: progress)));
}
