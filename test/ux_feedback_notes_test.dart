// The in-app feedback notes (user's request, 2 Dec 2026): the button over every
// screen, the sheet, the notes kept across a restart, "Copy all" as one block
// of Markdown with fixed labels, Clear, the count on the button and the
// Settings switch. On a Tower screen the note carries the run's state.
// Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/app_info.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/feedback/feedback_notes.dart';
import 'package:narrative_data_app/feedback/feedback_ui.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();

  test('the Markdown has fixed labels and the Tower block', () {
    final note = FeedbackNote(
      comment: 'The petals cross the title.\nSecond line.',
      screen: 'Tower floor screen',
      time: DateTime(2026, 12, 2, 18, 40, 3),
      lines: const [('version', '2.10.98 (build 1180)'), ('language', 'en')],
      tower: const [('seed', '5'), ('floor', '4 (band 1)')],
      fight: const [('round', '3'), ('foes', 'ghoul 4/10')],
    );
    final md = feedbackMarkdown([note, note]);
    expect(md, startsWith('# Feedback notes (2)'));
    expect(md, contains('## Note 1 · Tower floor screen'));
    expect(md, contains('## Note 2 · Tower floor screen'));
    expect(md, contains('> The petals cross the title.\n> Second line.'));
    expect(md, contains('- version: 2.10.98 (build 1180)'));
    expect(md, contains('Tower:\n- seed: 5\n- floor: 4 (band 1)'));
    expect(md, contains('Fight:\n- round: 3\n- foes: ghoul 4/10'));
    // Saved and read back whole.
    final back = FeedbackNote.fromJson(jsonDecode(jsonEncode(note.toJson())))!;
    expect(feedbackMarkdown([back]), feedbackMarkdown([note]));
  });

  // One test for every widget case (a second one in a file leaks state).
  testWidgets('the button, the sheet, copy, clear and the switch', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    final run = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 11,
      data: data,
    );
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(run.toJson()),
    });
    usePhone(tester, const Size(412, 860));
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: const ProviderScope(child: MyApp()),
      ),
    );
    await settleApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );

    // The button is on the first screen, no count yet.
    expect(find.byKey(const Key('feedback_button')), findsOneWidget);
    expect(find.byKey(const Key('feedback_count')), findsNothing);

    // On a Tower floor.
    final nav = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(feedbackNavigatorKeyProvider).currentState!;
    nav.push(MaterialPageRoute<void>(builder: (_) => const TowerFloorScreen()));
    await settleApp(tester);
    Future<void> shot(String name) async {
      if (shots == null) return;
      Directory(shots).createSync(recursive: true);
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/feedback-$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    await shot('floor');
    // A fight is open under the screen: its snapshot joins the notes.
    final hub = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(fightSnapshotProvider);
    final owner = Object();
    hub.attach(
      owner,
      () => {
        'round': '2',
        'foes': 'brine_jack 84/89',
        'hero': '29/29',
        'mana': '6/6',
        'dice': 'hero 1',
        'anomaly': 'none',
        'weather': 'rain',
        'ground': 'none',
        'modifiers': 'tower',
      },
    );
    await tester.tap(find.byKey(const Key('feedback_button')));
    await settleApp(tester);
    expect(find.byKey(const Key('feedback_sheet')), findsOneWidget);
    expect(find.text('Screen: Tower floor screen'), findsOneWidget);
    // The button again closes the sheet (it is a toggle, not a second sheet).
    await tester.tap(
      find.byKey(const Key('feedback_button')),
      warnIfMissed: false,
    );
    await settleApp(tester);
    expect(find.byKey(const Key('feedback_sheet')), findsNothing);
    await tester.tap(find.byKey(const Key('feedback_button')));
    await settleApp(tester);
    expect(find.byKey(const Key('feedback_sheet')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('feedback_text')),
      'The title is cut at 360.',
    );
    await tester.tap(find.byKey(const Key('feedback_add')));
    await settleApp(tester);
    await tester.enterText(
      find.byKey(const Key('feedback_text')),
      'The rail needs a number.\nSecond line.',
    );
    await tester.tap(find.byKey(const Key('feedback_add')));
    await settleApp(tester);
    expect(find.byKey(const Key('feedback_note_1')), findsOneWidget);
    await shot('sheet');
    await tester.tap(find.byKey(const Key('feedback_copy')));
    await settleApp(tester);
    expect(copied, isNotNull);
    expect(copied, startsWith('# Feedback notes (2)'));
    expect(copied, contains('## Note 1 · Tower floor screen'));
    expect(copied, contains('> The title is cut at 360.'));
    expect(copied, contains('- version: ${AppInfo.version} (build'));
    expect(copied, contains('- size: 412 x 860 dp'));
    expect(copied, contains('Tower:\n- seed: 5'));
    expect(copied, contains('- calling: warrior'));
    expect(copied, contains('- rules: 11'));
    expect(copied, contains('- switches: '));
    expect(copied, contains('- sky: '));
    expect(copied, contains('- step: '));
    expect(
      'Fight:'.allMatches(copied!).length,
      2,
      reason: 'each note taken in a fight has the block',
    );
    expect(copied, contains('Fight:\n- round: 2\n- foes: brine_jack 84/89'));
    expect(copied, contains('- weather: rain'));
    hub.detach(owner);
    if (shots != null) {
      File('$shots/feedback-copied.md').writeAsStringSync(copied!);
    }

    // Close the sheet: the count shows on the button; the notes were saved.
    Navigator.of(tester.element(find.byKey(const Key('feedback_sheet')))).pop();
    await settleApp(tester);
    expect(find.byKey(const Key('feedback_count')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('feedback_count'))).data,
      '2',
    );
    final prefs = await tester.runAsync(SharedPreferences.getInstance);
    expect(prefs!.getString('feedback_notes_v1'), contains('title is cut'));

    // Clear.
    await tester.tap(find.byKey(const Key('feedback_button')));
    await settleApp(tester);
    await tester.tap(find.byKey(const Key('feedback_clear')));
    await settleApp(tester);
    expect(find.byKey(const Key('feedback_note_0')), findsNothing);
    expect(container.read(feedbackNotesProvider), isEmpty);
    Navigator.of(tester.element(find.byKey(const Key('feedback_sheet')))).pop();
    await settleApp(tester);
    expect(find.byKey(const Key('feedback_count')), findsNothing);

    // The Settings switch hides the button.
    await container.read(feedbackEnabledProvider.notifier).setEnabled(false);
    await settleApp(tester);
    expect(find.byKey(const Key('feedback_button')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
