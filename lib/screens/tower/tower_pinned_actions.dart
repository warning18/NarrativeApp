// The way on stays in sight (#1764): on a short phone the Tower's steps
// around the fight (Take, Change / Confirm, Place it here, Enter Battle) put
// their buttons below the screen, and nothing said the page scrolled. Here
// the page scrolls and its buttons stay fixed at the bottom, on a calm dark
// ground whose top edge fades into the page, as the fight's own row does.
import 'package:flutter/material.dart';

import 'ink/ink_palette.dart';

/// How far the dark ground fades in above the buttons: the page goes on
/// under it.
const double towerPinnedFade = 14;

/// A toast's margin that floats it just under the app bar, [lines] tall:
/// over the page's header, never on a fixed row's buttons (#1764).
EdgeInsets towerToastUnderBar(BuildContext context, int lines) {
  final media = MediaQuery.of(context);
  // The app keeps 12 px free at the foot (main.dart); a line about 20 px.
  final page = media.size.height - media.padding.bottom - 12;
  final top = media.padding.top + kToolbarHeight + 8;
  final height = 28.0 + 20.0 * lines;
  final bottom = page - top - height;
  return EdgeInsets.fromLTRB(16, 0, 16, bottom < 8 ? 8 : bottom);
}

/// [body] scrolls (it brings its own scroll view); [actions] stay fixed at
/// the bottom.
class TowerPinnedActions extends StatelessWidget {
  const TowerPinnedActions({
    super.key,
    required this.body,
    required this.actions,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 10),
  });

  final Widget body;
  final Widget actions;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: body),
          DecoratedBox(
            key: const Key('tower_pinned_actions'),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.18],
                colors: [
                  inkBlack.withValues(alpha: 0),
                  inkBlack.withValues(alpha: 0.82),
                ],
              ),
            ),
            child: Padding(
              padding: padding.copyWith(top: padding.top + towerPinnedFade),
              child: actions,
            ),
          ),
        ],
      );
}
