// UX (2.10.571): a clan's standing notice has a slot of its own on the door
// page, one short line above the doors; it never stands over a choice. Off the
// door page it is the same toast as before.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart';

void main() {
  testWidgets('the door page takes the toast into its slot, and gives it up',
      (t) async {
    late BuildContext page;
    await t.pumpWidget(
        MaterialApp(home: Scaffold(body: Builder(builder: (context) {
      page = context;
      return const SizedBox();
    }))));
    // Off the door page: the toast, as before.
    showTowerStandingToast(page, 'Le Domaine vous estime davantage.',
        short: 'Domaine\u00a0: Estime 0 → 1');
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('tower_standing_toast')), findsOneWidget);
    expect(towerDoorNotice.value, isNull);
    // The door page opens its slot: the toast becomes its line.
    towerDoorSlotOpened();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('tower_standing_toast')), findsNothing);
    expect(towerDoorNotice.value, 'Domaine\u00a0: Estime 0 → 1');
    // A toast raised while it is open goes straight to the slot.
    towerDoorNotice.value = null;
    showTowerStandingToast(page, 'La Veille vous estime davantage.',
        short: 'Veille\u00a0: Estime 1 → 2');
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('tower_standing_toast')), findsNothing);
    expect(towerDoorNotice.value, 'Veille\u00a0: Estime 1 → 2');
    // A toast with no short form (the start screen's) is still a toast.
    showTowerStandingToast(page, 'Something else');
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('tower_standing_toast')), findsOneWidget);
    // The door page closes: its line goes.
    towerDoorSlotClosed();
    await t.pump();
    await t.pump();
    expect(towerDoorNotice.value, isNull);
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets(
      'two notices waiting are both said; a second door page does not '
      'break the first', (t) async {
    late BuildContext page;
    await t.pumpWidget(
        MaterialApp(home: Scaffold(body: Builder(builder: (context) {
      page = context;
      // A door page's own listener, built while another opens.
      return ValueListenableBuilder<String?>(
          valueListenable: towerDoorNotice,
          builder: (_, v, __) => Text(v ?? '-'));
    }))));
    showTowerStandingToast(page, 'one', short: 'Domaine\u00a0: Estime 0 → 1');
    showTowerStandingToast(page, 'two', short: 'Veille\u00a0: Estime 1 → 2');
    await t.pump(const Duration(milliseconds: 400));
    // The first door page opens: both lines, joined.
    towerDoorSlotOpened();
    await t.pump();
    await t.pump();
    expect(towerDoorNotice.value,
        'Domaine\u00a0: Estime 0 → 1 \u00b7 Veille\u00a0: Estime 1 → 2');
    // A second door page opens while the first is still up: no error.
    towerDoorSlotOpened();
    await t.pump();
    await t.pump();
    expect(t.takeException(), isNull);
    // The first closes: the line stays for the second; the last clears it.
    towerDoorSlotClosed();
    await t.pump();
    await t.pump();
    expect(towerDoorNotice.value, isNotNull);
    towerDoorSlotClosed();
    await t.pump();
    await t.pump();
    expect(towerDoorNotice.value, isNull);
    await t.pump(const Duration(seconds: 6));
  });
}
