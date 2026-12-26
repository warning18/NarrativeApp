// The Tower fight's panels take the spare height of a tall phone (UX-2):
// none on a short or ordinary one, more as the screen grows, never more than
// 120 px.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show towerPanelSpare;

void main() {
  test('no spare on a short phone, a share of the rest on a tall one', () {
    expect(towerPanelSpare(640), 0);
    expect(towerPanelSpare(740), 0);
    expect(towerPanelSpare(780), 0);
    expect(towerPanelSpare(800), closeTo(12, 0.01));
    expect(towerPanelSpare(915), closeTo(81, 0.01));
    expect(towerPanelSpare(980), closeTo(120, 0.01));
    expect(towerPanelSpare(1400), 120);
  });
}
