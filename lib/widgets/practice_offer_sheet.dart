import 'package:flutter/material.dart';

import '../theme/palette.dart';

/// The practice fight's offer as a bottom sheet in the practice look: a title,
/// a few lines, the two answers; on the "again?" version a "Don't ask again"
/// box. Returns whether the player took the practice and, on the "again?",
/// whether they asked not to be asked again. A swipe or a tap outside is a
/// no.
Future<({bool yes, bool mute})> showPracticeOfferSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String play,
  required String skip,
  String? muteLabel,
}) async {
  var mute = false;
  final yes = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Material(
            key: const Key('practice_offer'),
            color: Palette.practiceParchment,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Palette.practiceEdge, width: 2.5),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Palette.practiceEdge,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Palette.practiceInk,
                      height: 1.3,
                    ),
                  ),
                  if (muteLabel != null)
                    StatefulBuilder(
                      builder: (context, setState) => CheckboxListTile(
                        key: const Key('practice_mute'),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                        activeColor: Palette.practiceGreen,
                        value: mute,
                        onChanged: (v) => setState(() => mute = v ?? false),
                        title: Text(muteLabel),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          key: const Key('practice_offer_yes'),
                          onPressed: () => Navigator.of(sheetContext).pop(true),
                          style: FilledButton.styleFrom(
                            backgroundColor: Palette.practiceGreen,
                            foregroundColor: Palette.apolloCream,
                            minimumSize: const Size.fromHeight(46),
                          ),
                          child: Text(play),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          key: const Key('practice_offer_no'),
                          onPressed: () =>
                              Navigator.of(sheetContext).pop(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Palette.practiceEdge,
                            side: const BorderSide(
                              color: Palette.practiceEdge,
                              width: 2,
                            ),
                            minimumSize: const Size.fromHeight(46),
                          ),
                          child: Text(skip),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
  return (yes: yes ?? false, mute: mute);
}
