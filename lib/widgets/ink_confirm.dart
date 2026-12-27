// The app's yes/no dialog (v1.871): a title, a line of words, Cancel on the
// left and the act on the right. The same dialog was written out by hand at
// dozens of places; this is the plain case, and the answer is a bool.
import 'package:flutter/material.dart';

import '../theme/frame_style.dart' show FrameBorder;

/// Asks [title] / [body] (or a [content] widget) and answers true for
/// [confirm], false for [cancel] or a tap outside. The act is a filled button
/// unless [filled] is false (a quiet text button, for a reset).
Future<bool> showInkConfirm(
  BuildContext context, {
  String? title,
  String? body,
  Widget? content,
  required String cancel,
  required String confirm,
  bool filled = true,
  Key? dialogKey,
  Key? confirmKey,
}) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      // The stitched frame is a ring as wide as its art (24 px at the Tower's
      // scale); the dialog's own paddings are smaller, so the first line ran
      // under the top of the ring. Inside the ring, with a little air.
      final shape = Theme.of(dialogContext).dialogTheme.shape;
      final ring = shape is FrameBorder ? shape.inset : 0.0;
      final side = ring == 0 ? 24.0 : ring + 6;
      final top = ring == 0 ? 24.0 : ring + 8;
      return AlertDialog(
        key: dialogKey,
        titlePadding: ring == 0
            ? null
            : EdgeInsets.fromLTRB(
                side,
                top,
                side,
                content == null && body == null ? 16 : 0,
              ),
        contentPadding: ring == 0
            ? null
            : EdgeInsets.fromLTRB(side, title == null ? top : 12, side, 16),
        actionsPadding:
            ring == 0 ? null : EdgeInsets.fromLTRB(side, 0, side, ring + 6),
        title: title == null ? null : Text(title),
        content: content ?? (body == null ? null : Text(body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancel),
          ),
          if (filled)
            FilledButton(
              key: confirmKey,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirm),
            )
          else
            TextButton(
              key: confirmKey,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirm),
            ),
        ],
      );
    },
  );
  return yes ?? false;
}

/// One choice of [showInkChoice]: a button with its [label] (and a quieter
/// [sub] line), answering [value]; dimmed and dead when not [enabled].
class InkChoice<T> {
  const InkChoice({
    required this.value,
    required this.label,
    this.sub,
    this.enabled = true,
    this.key,
  });

  final T value;
  final String label;
  final String? sub;
  final bool enabled;
  final Key? key;
}

/// A pop-in that asks one thing: [title] / [body], one button for each of
/// [choices], and [back] under them. Answers the chosen value, null for
/// [back] or a tap outside (the one-choice-a-screen rule: a good of the
/// store, a die, a face, each in its own pop-in).
Future<T?> showInkChoice<T>(
  BuildContext context, {
  String? title,
  String? body,
  required List<InkChoice<T>> choices,
  required String back,
  Widget? content,
  Key? dialogKey,
  Key? backKey,
}) =>
    showDialog<T>(
      context: context,
      builder: (dialogContext) {
        final shape = Theme.of(dialogContext).dialogTheme.shape;
        final ring = shape is FrameBorder ? shape.inset : 0.0;
        final side = ring == 0 ? 24.0 : ring + 6;
        final top = ring == 0 ? 24.0 : ring + 8;
        return AlertDialog(
          key: dialogKey,
          titlePadding: ring == 0
              ? null
              : EdgeInsets.fromLTRB(side, top, side, body == null ? 12 : 0),
          contentPadding: ring == 0
              ? null
              : EdgeInsets.fromLTRB(side, title == null ? top : 12, side, 8),
          actionsPadding:
              ring == 0 ? null : EdgeInsets.fromLTRB(side, 0, side, ring + 6),
          title: title == null ? null : Text(title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (body != null) ...[Text(body), const SizedBox(height: 12)],
                if (content != null) ...[content, const SizedBox(height: 12)],
                for (final c in choices)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FilledButton(
                      key: c.key,
                      onPressed: c.enabled
                          ? () => Navigator.of(dialogContext).pop(c.value)
                          : null,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(c.label, textAlign: TextAlign.center),
                          if (c.sub != null)
                            Text(
                              c.sub!,
                              textAlign: TextAlign.center,
                              style:
                                  Theme.of(dialogContext).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              key: backKey,
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(back),
            ),
          ],
        );
      },
    );
