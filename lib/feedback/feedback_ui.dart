// The feedback button and its sheet (see feedback_notes.dart): a small round
// button at the right end of the screen's header (under the status bar, level
// with the title and the actions; the app bars keep that corner free, see
// feedbackBarReserve), with the count of notes; a tap opens the sheet to write
// a note about the screen, copy them all or clear them.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../theme/icon_sizes.dart';
import 'feedback_notes.dart';

/// The app's navigator, for the sheet (the button sits above it).
/// One key per app (per ProviderScope), so a restarted app never inherits
/// the old navigator and its routes.
final feedbackNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
    (ref) => GlobalKey<NavigatorState>(debugLabel: 'app_navigator'));

/// The button's size.
const double feedbackButtonSize = 32;

/// The width the app bars keep free at their right end for the button (the
/// theme's AppBarTheme.actionsPadding): their actions end before it.
const double feedbackBarReserve = 44;

/// The button over every screen (nothing while the Settings switch is off).
class FeedbackButton extends ConsumerWidget {
  const FeedbackButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(feedbackEnabledProvider)) return const SizedBox.shrink();
    final count = ref.watch(feedbackNotesProvider).length;
    return Positioned(
      // Level with the header's own row, in the corner its actions leave free.
      top: MediaQuery.paddingOf(context).top +
          (kToolbarHeight - feedbackButtonSize) / 2,
      right: (feedbackBarReserve - feedbackButtonSize) / 2,
      child: Semantics(
        button: true,
        label: tr(ref, 'feedback_button_label'),
        child: GestureDetector(
          key: const Key('feedback_button'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _open(context, ref),
          child: SizedBox(
            width: feedbackButtonSize,
            height: feedbackButtonSize,
            child: Stack(clipBehavior: Clip.none, children: [
              Container(
                width: feedbackButtonSize,
                height: feedbackButtonSize,
                decoration: BoxDecoration(
                    color: const Color(0xE6101014),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white70, width: 1.5)),
                child: const Icon(Icons.rate_review_outlined,
                    size: IconSize.inline, color: Colors.white),
              ),
              if (count > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                        color: const Color(0xFFB3141B),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text('$count',
                        key: const Key('feedback_count'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.none)),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final key = ref.read(feedbackNavigatorKeyProvider);
    final navigator = key.currentState;
    final nav = key.currentContext;
    if (navigator == null || nav == null) return;
    final routes = ref.read(feedbackRoutesProvider);
    // What the app shows is read now, before the sheet covers it.
    final page = routes.topPage;
    final overlay = routes.overlayOpen;
    final probe =
        captureFeedback(ref, nav, comment: '', page: page, overlay: overlay);
    await showModalBottomSheet<void>(
      context: nav,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FeedbackSheet(probe: probe),
    );
  }
}

/// The sheet: a field for a note about the screen it was opened on, the notes
/// already written, Copy all and Clear.
class FeedbackSheet extends ConsumerStatefulWidget {
  const FeedbackSheet({super.key, required this.probe});

  /// The state of the app when the button was pressed (its comment is empty).
  final FeedbackNote probe;

  @override
  ConsumerState<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends ConsumerState<FeedbackSheet> {
  final _text = TextEditingController();
  String _said = '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final comment = _text.text.trim();
    if (comment.isEmpty) return;
    final p = widget.probe;
    await ref.read(feedbackNotesProvider.notifier).add(FeedbackNote(
        comment: comment,
        screen: p.screen,
        time: p.time,
        lines: p.lines,
        tower: p.tower,
        fight: p.fight));
    if (!mounted) return;
    _text.clear();
    setState(() => _said = tr(ref, 'feedback_added'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notes = ref.watch(feedbackNotesProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        key: const Key('feedback_sheet'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr(ref, 'feedback_title'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text('${tr(ref, 'feedback_about')}: ${widget.probe.screen}',
                key: const Key('feedback_screen'),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            TextField(
              key: const Key('feedback_text'),
              controller: _text,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: tr(ref, 'feedback_hint'),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('feedback_add'),
              onPressed: _add,
              child: Text(tr(ref, 'feedback_add')),
            ),
            if (_said.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_said, key: const Key('feedback_said')),
              ),
            const Divider(height: 24),
            Text(tr(ref, 'feedback_saved').replaceAll('{n}', '${notes.length}'),
                style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            if (notes.isEmpty)
              Text(tr(ref, 'feedback_empty'), style: theme.textTheme.bodySmall)
            else
              for (var i = 0; i < notes.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                      '${i + 1}. ${notes[i].screen}: '
                      '${notes[i].comment.replaceAll('\n', ' ')}',
                      key: Key('feedback_note_$i'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium),
                ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('feedback_copy'),
                  onPressed: notes.isEmpty
                      ? null
                      : () async {
                          await copyFeedback(notes);
                          if (!mounted) return;
                          setState(() => _said = tr(ref, 'feedback_copied')
                              .replaceAll('{n}', '${notes.length}'));
                        },
                  child: Text(tr(ref, 'feedback_copy_all')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  key: const Key('feedback_clear'),
                  onPressed: notes.isEmpty
                      ? null
                      : () async {
                          await ref
                              .read(feedbackNotesProvider.notifier)
                              .clear();
                          if (!mounted) return;
                          setState(() => _said = tr(ref, 'feedback_cleared'));
                        },
                  child: Text(tr(ref, 'feedback_clear')),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
