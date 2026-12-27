import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/widgets/payoff_flare.dart';

void main() {
  Widget host(
    ValueNotifier<int> tick, {
    bool enabled = true,
    bool reduced = false,
  }) =>
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Center(
            child: PayoffFlare(
              trigger: tick,
              enabled: enabled,
              child: const SizedBox(width: 100, height: 20),
            ),
          ),
        ),
      );

  testWidgets('the bar frame flares on a tick and is gone after', (t) async {
    final tick = ValueNotifier(0);
    await t.pumpWidget(host(tick));
    expect(find.byKey(const Key('payoff_flare')), findsNothing);
    tick.value++;
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('payoff_flare')), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('payoff_flare')), findsNothing);
  });

  testWidgets('no flare when effects are off or motion is reduced', (t) async {
    final tick = ValueNotifier(0);
    await t.pumpWidget(host(tick, enabled: false));
    tick.value++;
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('payoff_flare')), findsNothing);
    final tick2 = ValueNotifier(0);
    await t.pumpWidget(host(tick2, reduced: true));
    tick2.value++;
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('payoff_flare')), findsNothing);
  });
}
