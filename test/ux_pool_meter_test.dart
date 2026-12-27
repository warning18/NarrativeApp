import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/widgets/pool_meter.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Material(child: Center(child: child)),
    );

void main() {
  testWidgets(
    'pool meter: partial reads nothing, full is bracketed, over adds hot pips',
    (tester) async {
      await tester.pumpWidget(_wrap(const PoolMeter(mana: 3, maxMana: 6)));
      expect(find.byKey(const Key('pool_label')), findsNothing);
      expect(find.byKey(const Key('pool_full_bracket')), findsNothing);

      await tester.pumpWidget(_wrap(const PoolMeter(mana: 6, maxMana: 6)));
      expect(find.byKey(const Key('pool_full_bracket')), findsOneWidget);
      expect(find.text('FULL'), findsOneWidget);

      // The new fight pages say no word for a full pool (the number is gold).
      await tester.pumpWidget(
        _wrap(const PoolMeter(mana: 6, maxMana: 6, showFull: false)),
      );
      expect(find.text('FULL'), findsNothing);
      expect(find.byKey(const Key('pool_full_bracket')), findsOneWidget);

      await tester.pumpWidget(
        _wrap(const PoolMeter(mana: 6, maxMana: 6, overflow: 2)),
      );
      expect(find.text('OVER +2'), findsOneWidget);
      expect(find.byKey(const Key('pool_over_pip_1')), findsOneWidget);
      expect(find.byKey(const Key('pool_over_pip_2')), findsNothing);
    },
  );

  testWidgets(
    'pool meter: BLOT only while over the top; under it the spill is a quiet note',
    (tester) async {
      await tester.pumpWidget(
        _wrap(const PoolMeter(mana: 2, maxMana: 4, overflow: 2)),
      );
      expect(
        find.text('OVER +2'),
        findsNothing,
        reason: 'back under the top: not over any more',
      );
      expect(find.text('blotted +2 this round'), findsOneWidget);
      expect(
        find.byKey(const Key('pool_over_pip_1')),
        findsOneWidget,
        reason: 'the spilled dots stay, dimmed',
      );
      expect(find.byKey(const Key('pool_full_bracket')), findsNothing);
      // Nothing spilt: nothing said.
      await tester.pumpWidget(_wrap(const PoolMeter(mana: 2, maxMana: 4)));
      expect(find.byKey(const Key('pool_label')), findsNothing);
    },
  );

  testWidgets('pool meter: a held spell shows its line, not the state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const PoolMeter(
          mana: 3,
          maxMana: 6,
          spend: 2,
          spendLine: 'Arc: 3 → 1/6 DRY',
        ),
      ),
    );
    expect(find.text('Arc: 3 → 1/6 DRY'), findsOneWidget);
  });

  testWidgets('frost pips: count, then melted when the Chill falls to 0', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const FrostPips(stacks: 2, cap: 3)));
    expect(find.text('2/3'), findsOneWidget);
    await tester.pumpWidget(_wrap(const FrostPips(stacks: 0, cap: 3)));
    await tester.pump();
    expect(find.text('FROST MELTED'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('0/3'), findsOneWidget);
  });

  test('a press of 350 ms or more is a hold (previews, never casts)', () {
    expect(isPoolHold(const Duration(milliseconds: 120)), isFalse);
    expect(isPoolHold(const Duration(milliseconds: 349)), isFalse);
    expect(isPoolHold(const Duration(milliseconds: 350)), isTrue);
    expect(isPoolHold(const Duration(seconds: 2)), isTrue);
  });

  testWidgets('a pour drops Art\'s spark orb into the pip it filled', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const PoolMeter(mana: 1, maxMana: 6)));
    expect(find.byKey(const Key('pool_spark_orb')), findsNothing);
    await tester.pumpWidget(_wrap(const PoolMeter(mana: 2, maxMana: 6)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('pool_spark_orb')), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
