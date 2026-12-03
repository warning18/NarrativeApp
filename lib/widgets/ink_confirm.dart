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
                side, top, side, content == null && body == null ? 16 : 0),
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
