// The Green Descent's map view (lib/widgets/descent_map_view.dart): what a
// node is for the party, the strip that opens the whole map, a way picked
// and gone down, and that it fits a 320 px phone in both languages.
//
// Pictures (never in CI): MAP_SHOTS=<folder> flutter test test/map_descent_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart' show trFor;
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/widgets/descent_map_view.dart';

import 'support/fonts.dart';
import 'support/pump.dart';

/// A way down [steps] nodes of [map]: the leftmost way at each step.
List<String> _walk(DescentMap map, int steps) {
  final path = [map.entry.id];
  while (path.length < steps) {
    path.add(map.nodes[path.last]!.next.first);
  }
  return path;
}

void main() {
  final shots = Platform.environment['MAP_SHOTS'];
  final map = descentMapOf(7);

  test('each node is travelled, here, next, ahead or lost', () {
    final path = _walk(map, 4);
    final progress = DescentProgress(map, path);
    expect(progress.depth, 4);
    expect(progress.stateOf(path.last), DescentNodeState.here);
    expect(progress.stateOf(path.first), DescentNodeState.travelled);
    for (final id in map.nodes[path.last]!.next) {
      expect(progress.stateOf(id), DescentNodeState.next);
    }
    expect(progress.ways.map((n) => n.id), map.nodes[path.last]!.next);
    // The heart can always be reached; a node above the party that was not
    // walked cannot.
    expect(
      progress.stateOf(descentNodeId(descentDepths, descentMiddleLane)),
      DescentNodeState.ahead,
    );
    final passed = map.atDepth(2).where((n) => !path.contains(n.id));
    for (final n in passed) {
      expect(progress.stateOf(n.id), DescentNodeState.lost);
    }
    expect(progress.walked(path[0], path[1]), isTrue);
    expect(progress.walked(path[1], path[0]), isFalse);
  });

  test('before the way in, the first node is the one way', () {
    final progress = DescentProgress(map, const []);
    expect(progress.ways.single.id, map.entry.id);
    expect(progress.stateOf(map.entry.id), DescentNodeState.next);
  });

  test('every node of every depth has its place, three lanes at most', () {
    const layout = DescentLayout(width: 292, rowHeight: 58, node: 34);
    for (var d = 1; d <= descentDepths; d++) {
      final row = map.atDepth(d);
      expect(row.length, inInclusiveRange(1, descentLanes));
      for (final n in row) {
        final c = layout.at(n);
        expect(c.dx - 17, greaterThanOrEqualTo(0));
        expect(c.dx + 17, lessThanOrEqualTo(292));
        expect(layout.hit(map, c)?.id, n.id);
      }
      // Two nodes of a depth never touch.
      for (var i = 1; i < row.length; i++) {
        expect(
          layout.at(row[i]).dx - layout.at(row[i - 1]).dx,
          greaterThanOrEqualTo(44),
        );
      }
    }
  });

  for (final (width, height) in [(412.0, 860.0), (320.0, 640.0)]) {
    for (final language in [AppLanguage.en, AppLanguage.fr]) {
      final tag = '${width.toInt()}-${language.name}';
      testWidgets('one depth at a time, then the whole map, at $tag', (
        tester,
      ) async {
        await tester.runAsync(loadAppFonts);
        SharedPreferences.setMockInitialValues({});
        usePhone(tester, Size(width, height));
        final container = ProviderContainer();
        addTearDown(container.dispose);
        await container
            .read(appLanguageProvider.notifier)
            .setLanguage(language);
        var path = _walk(map, 4);
        // A depth with a choice, so there is something to pick.
        while (map.nodes[path.last]!.next.length < 2) {
          path = _walk(map, path.length + 1);
        }
        final gone = <String>[];
        final key = GlobalKey();
        final nav = GlobalKey<NavigatorState>();
        late StateSetter rebuild;
        Widget page(BuildContext context) => Scaffold(
              backgroundColor: Colors.black,
              // The run's own screen will give the header; a stand-in here.
              appBar: AppBar(
                leading: const BackButton(),
                title: Text(trFor(language, 'descent_title')),
              ),
              body: StatefulBuilder(
                builder: (context, setState) {
                  rebuild = setState;
                  final progress = DescentProgress(map, path);
                  return DescentDepthView(
                    progress: progress,
                    onGo: (n) => gone.add(n.id),
                    onOpenMap: () => nav.currentState!.push(
                      MaterialPageRoute(
                        builder: (_) => DescentMapScreen(
                          progress: progress,
                          onGo: (n) => gone.add(n.id),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: RepaintBoundary(
              key: key,
              child: MaterialApp(
                navigatorKey: nav,
                debugShowCheckedModeBanner: false,
                theme: buildAppTheme(
                  container.read(appPaletteProvider).schemeFor(Brightness.dark),
                ),
                home: Builder(builder: page),
              ),
            ),
          ),
        );
        await tester.pump();
        Future<void> shot(String name) async {
          if (shots == null) return;
          await tester.runAsync(() async {
            final b = key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
            final image = await b.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            File('$shots/descent-$name-$tag.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }

        expect(tester.takeException(), isNull);
        // The wall beside the strip stays out of it (it once spilled over
        // the strip's right-hand marks).
        final wall = tester.renderObjectList<RenderCustomPaint>(
          find.descendant(
            of: find.byType(DescentDepthView),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is DescentWallPainter,
            ),
          ),
        );
        final strip = tester.getRect(find.byKey(const Key('descent_minimap')));
        for (final w in wall) {
          expect(
            w.localToGlobal(Offset.zero).dx,
            greaterThanOrEqualTo(strip.right),
          );
        }
        final ways = map.nodes[path.last]!.next;
        // Nothing is picked yet: "Go down" does nothing.
        await tester.tap(find.byKey(const Key('descent_go')));
        expect(gone, isEmpty);
        // Each way is a card at least 48 px tall; picking one arms the button.
        for (final id in ways) {
          expect(
            tester.getSize(find.byKey(Key('descent_way_$id'))).height,
            greaterThanOrEqualTo(48),
          );
        }
        await tester.tap(find.byKey(Key('descent_way_${ways.last}')));
        await tester.pump();
        await shot('1-depth');
        await tester.tap(find.byKey(const Key('descent_go')));
        expect(gone, [ways.last]);
        expect(
          tester.getSize(find.byKey(const Key('descent_go'))).height,
          greaterThanOrEqualTo(48),
        );

        // The strip opens the whole map, on the depth stood on.
        await tester.tap(find.byKey(const Key('descent_minimap')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('descent_route')), findsOneWidget);
        expect(find.byKey(const Key('descent_map_hint')), findsOneWidget);
        await shot('2-map');
        // A tap on a way down picks it and offers "Go down".
        final route = find.byKey(const Key('descent_route'));
        final box = tester.getSize(route);
        final narrow = width < 360;
        final layout = DescentLayout(
          width: box.width,
          rowHeight: narrow ? 58 : 72,
          node: narrow ? 34 : 40,
          top: 12,
        );
        final target = map.nodes[ways.first]!;
        await tester.tapAt(tester.getTopLeft(route) + layout.at(target));
        await tester.pump();
        expect(find.byKey(const Key('descent_map_picked')), findsOneWidget);
        await shot('3-map-picked');
        gone.clear();
        await tester.tap(find.byKey(const Key('descent_go')));
        await tester.pumpAndSettle();
        expect(gone, [ways.first]);
        expect(find.byKey(const Key('descent_route')), findsNothing);
        expect(tester.takeException(), isNull);

        // Further down: the last stretch and the heart.
        path = _walk(map, descentDepths - 1);
        rebuild(() {});
        await tester.pump();
        expect(tester.takeException(), isNull);
        await shot('4-depth-23');
        await tester.tap(find.byKey(const Key('descent_minimap')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await shot('5-map-bottom');
      });
    }
  }

  // The pictures of the map's pass: depth 1, the fork under the first gate,
  // depth 18 with its path, each as the depth view and as the whole map.
  for (final width in [412.0, 360.0]) {
    for (final language in [AppLanguage.en, AppLanguage.fr]) {
      for (final depth in [1, 6, 18]) {
        testWidgets(
          'pictures: depth $depth at ${width.toInt()} ${language.name}',
          skip: shots == null,
          (tester) async {
            await tester.runAsync(loadAppFonts);
            SharedPreferences.setMockInitialValues({});
            usePhone(tester, Size(width, width > 400 ? 860 : 760));
            final container = ProviderContainer();
            addTearDown(container.dispose);
            await container
                .read(appLanguageProvider.notifier)
                .setLanguage(language);
            final progress = DescentProgress(map, _walk(map, depth));
            final key = GlobalKey();
            final nav = GlobalKey<NavigatorState>();
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: RepaintBoundary(
                  key: key,
                  child: MaterialApp(
                    navigatorKey: nav,
                    debugShowCheckedModeBanner: false,
                    theme: buildAppTheme(
                      container
                          .read(appPaletteProvider)
                          .schemeFor(Brightness.dark),
                    ),
                    home: Scaffold(
                      backgroundColor: Colors.black,
                      appBar: AppBar(
                        leading: const BackButton(),
                        title: Text(trFor(language, 'descent_title')),
                      ),
                      body: DescentDepthView(
                        progress: progress,
                        onGo: (_) {},
                        onOpenMap: () => nav.currentState!.push(
                          MaterialPageRoute(
                            builder: (_) => DescentMapScreen(
                              progress: progress,
                              onGo: (_) {},
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 300));
            Future<void> shot(String name) async {
              await tester.runAsync(() async {
                final b = key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
                final image = await b.toImage(pixelRatio: 2);
                final bytes = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                File(
                  '$shots/pass-d$depth-$name-${width.toInt()}-${language.name}.png',
                )
                  ..createSync(recursive: true)
                  ..writeAsBytesSync(bytes!.buffer.asUint8List());
              });
            }

            final ways = progress.ways;
            if (ways.length > 1) {
              await tester.tap(find.byKey(Key('descent_way_${ways.first.id}')));
              await tester.pump();
            }
            await shot('view');
            await tester.tap(find.byKey(const Key('descent_minimap')));
            await tester.pumpAndSettle();
            await tester.pump(const Duration(milliseconds: 300));
            await shot('map');
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
