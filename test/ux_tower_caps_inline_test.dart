// Ash and dust caps, settled leaves and petals and frost are painted inside
// their piece (InkSkyPainter, the settle painter), over its own box, so they
// move, tilt, fade and are clipped with it. This holds the box of each such
// painter to its piece's, under a scroll, a tilt and a fade.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_seasons.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';

import 'support/pump.dart';

Widget _panel(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: InkPaperPanel(
        key: ValueKey(label),
        child: SizedBox(height: 120, child: Text(label)),
      ),
    );

void main() {
  testWidgets('ash, dust, leaves and frost keep to their piece\'s box', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 640));
    final scroll = ScrollController();
    final tilt = ValueNotifier<double>(0);
    for (final (kind, season) in const [
      (WeatherKind.ash, TowerSeason.autumn),
      (WeatherKind.dust, TowerSeason.spring),
      (WeatherKind.ash, TowerSeason.winter),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          home: WeatherScope(
            id: 'inline_${kind.name}',
            kind: kind,
            season: season,
            fall: 1,
            child: Material(
              color: inkBlack,
              child: ValueListenableBuilder<double>(
                valueListenable: tilt,
                builder: (_, a, child) =>
                    Transform.rotate(angle: a, child: child),
                child: ListView(
                  controller: scroll,
                  children: [for (var i = 0; i < 6; i++) _panel('p$i')],
                ),
              ),
            ),
          ),
        ),
      );
      // Long enough for the leaves and the frost to come.
      for (var i = 0; i < 160; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      var checked = 0;
      for (final (offset, angle) in const [
        (0.0, 0.0),
        (90.0, 0.0),
        (90.0, 0.06),
      ]) {
        scroll.jumpTo(offset);
        tilt.value = angle;
        await tester.pump(const Duration(milliseconds: 100));
        for (final e in find.byType(InkWeatherPiece).evaluate()) {
          final host = e.findRenderObject()! as RenderBox;
          if (!host.hasSize) continue;
          // The host's box: the piece's own render box, in global terms.
          final hostRect = MatrixUtils.transformRect(
            host.getTransformTo(null),
            Offset.zero & host.size,
          );
          void visit(RenderObject o) {
            if (o is RenderCustomPaint) {
              final name = '${o.painter.runtimeType}';
              if (name == 'InkSkyPainter' || name == '_SettlePainter') {
                final r = MatrixUtils.transformRect(
                  o.getTransformTo(null),
                  Offset.zero & o.size,
                );
                checked++;
                // Over the host's own box (a tilt turns both the same way:
                // compare their sizes and where they start, in the host).
                final inHost = MatrixUtils.transformRect(
                  o.getTransformTo(host),
                  Offset.zero & o.size,
                );
                expect(
                  inHost.left,
                  closeTo(0, 0.5),
                  reason: '$name ${kind.name} ${season.name} left',
                );
                expect(
                  inHost.top,
                  closeTo(0, 0.5),
                  reason: '$name ${kind.name} ${season.name} top',
                );
                expect(inHost.width, closeTo(host.size.width, 0.5));
                expect(inHost.height, closeTo(host.size.height, 0.5));
                expect(r.overlaps(hostRect), isTrue);
              }
            }
            o.visitChildren(visit);
          }

          visit(host);
        }
      }
      expect(
        checked,
        greaterThan(10),
        reason: '${kind.name} ${season.name}: painters seen',
      );
    }
    expect(tester.takeException(), isNull);
  });
}
