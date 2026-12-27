// The snow behind a page's content, never on its words (the art review, point
// 14): the scope's overlay hands its flakes to this page (SnowFlakesHandOff),
// which draws them under [child].
import 'package:flutter/widgets.dart';

import 'ink_snowfall.dart' show SnowFlakesLayer;
import 'ink_weather.dart' show SnowFlakesHandOff, inkSnowFieldOf;

/// [child] with the weather scope's flakes falling behind it.
class InkSnowBehind extends StatelessWidget {
  const InkSnowBehind({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final snow = inkSnowFieldOf(context);
    return SnowFlakesHandOff(
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          if (snow != null)
            Positioned.fill(child: SnowFlakesLayer(field: snow)),
          child,
        ],
      ),
    );
  }
}
