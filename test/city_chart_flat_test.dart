// The flat style of the city plans (lib/widgets/city_chart/city_chart_flat.dart):
// Saltmouth and Alster wear it, the other towns keep the earlier drawing
// until their own PR; it paints in the three looks, zoomed out and in; and its colours
// come from the shared palette.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/city_plan_record.dart';
import 'package:narrative_data_app/data/map_charts.dart';
import 'package:narrative_data_app/data/world_map.dart' show MapLook;
import 'package:narrative_data_app/widgets/city_chart/city_chart.dart';
import 'package:narrative_data_app/widgets/city_chart/city_chart_flat.dart';
import 'package:narrative_data_app/widgets/city_chart/city_chart_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final raw =
      jsonDecode(File('assets/gamedata/city_plans.json').readAsStringSync())
          as Map<String, dynamic>;
  CityChart chartOf(String id) =>
      CityChart.fromRecord(CityPlanRecord.fromJson(id, raw[id] as Map),
          districtNames: const {}, name: id);

  test('Saltmouth and Alster are drawn flat; the other towns are not yet', () {
    expect(cityChartFlatTowns, {'saltmouth', 'alster'});
    for (final id in raw.keys) {
      if (raw[id] is! Map) continue;
      expect(chartOf(id).flat, cityChartFlatTowns.contains(id), reason: id);
    }
  });

  test('a district colour snaps to a colour of the shared palette', () {
    expect(CityChartFlat.shared.length, 63);
    for (final c in const [
      Color(0xFFE0479E),
      Color(0xFF2F6FE0),
      Color(0xFF123456)
    ]) {
      expect(CityChartFlat.shared, contains(CityChartFlat.snap(c).toARGB32()));
    }
    expect(CityChartFlat.snap(const Color(0xFF0A0807)), cityChartInk);
  });

  test('the marks are 16 by 16', () {
    for (final mark in [
      CityChartFlat.here,
      CityChartFlat.lock,
      CityChartFlat.unknown
    ]) {
      expect(mark.length, 16);
      expect(mark.every((row) => row.length == 16), isTrue);
    }
  });

  testWidgets('the flat plan paints in the three looks, whole and zoomed in',
      (tester) async {
    final chart = chartOf('saltmouth');
    for (final look in MapLook.values) {
      for (final scale in [0.3, 1.2]) {
        final recorder = ui.PictureRecorder();
        final painter = CityChartPainter(
          chart: chart,
          palette: ChartPalette.of(look),
          scale: scale,
          offset: const Offset(10, 20),
          fitted: 0.3,
          explored: {chart.districts.first.id},
          locked: {chart.districts.last.id},
          partyAt: chart.districts.first.centre,
        );
        painter.paint(Canvas(recorder), const Size(360, 480));
        final picture = recorder.endRecording();
        final image = await tester.runAsync(() => picture.toImage(360, 480));
        final bytes = await tester.runAsync(
            () => image!.toByteData(format: ui.ImageByteFormat.rawRgba));
        // The ink line is on the picture: some pixel is the ink itself.
        final data = bytes!.buffer.asUint8List();
        var inked = 0;
        for (var i = 0; i < data.length; i += 4) {
          if (data[i] == 0x0A && data[i + 1] == 0x08 && data[i + 2] == 0x07) {
            inked++;
          }
        }
        expect(inked, greaterThan(50), reason: '$look at $scale');
      }
    }
    expect(tester.takeException(), isNull);
  });
}
