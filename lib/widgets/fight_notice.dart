import 'package:flutter/widgets.dart';

import 'immersive_notice.dart';
import 'tap_notice.dart' show noticeStay;

/// Where a fight page shows what a tap on a mark says: the new pages open it
/// over the die strip (their own scene stays in sight), so the widgets under
/// them ask this instead of opening the centred card.
class FightNoticeScope extends InheritedWidget {
  const FightNoticeScope({super.key, required this.show, required super.child});

  final void Function(IconData icon, String message) show;

  static FightNoticeScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FightNoticeScope>();

  @override
  bool updateShouldNotify(FightNoticeScope old) => false;
}

/// Says [message] with [icon]: on a fight page that has a scope, over its die
/// strip; anywhere else the centred card.
void showFightNotice(
  BuildContext context, {
  required IconData icon,
  required String message,
}) {
  final scope = FightNoticeScope.maybeOf(context);
  if (scope != null) {
    scope.show(icon, message);
  } else {
    showImmersiveNotice(
      context,
      icon: icon,
      message: message,
      duration: noticeStay(const Duration(milliseconds: 2200)),
    );
  }
}
