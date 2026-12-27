// The Tower's marks and unlocks (v1.847): the marks in hand, then the ten
// unlocks by kind with their cost, "Buy" when affordable, "Owned" when held
// (docs/proposals/the-tower-designs.md, screen 7).
import '../../data/tower/tower_clans_open.dart'
    show towerCallingsOpenOn, towerClansOpenOn, towerUnlockOffered;
import '../../widgets/fit_title.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_tables.dart';
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart';
import 'ink/ink_snow_behind.dart';
import 'tower_look.dart';
import 'tower_clan_rank_view.dart' show TowerClansTab;
import 'tower_marks_shop.dart';
import 'tower_providers.dart';
import '../../widgets/ink_panel.dart' show InkLabel;
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import '../../theme/icon_sizes.dart';
import '../../utils/pixel_icons/item_icons.dart' show ItemIcons;
import '../../utils/pixel_icons/pixel_icon.dart' show PixelIcon;
import '../../feedback/feedback_ui.dart' show FeedbackSlot;

/// The marks and unlocks, in the Tower's night theme (its body below).
class TowerMarksScreen extends StatelessWidget {
  const TowerMarksScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const TowerNight(child: _TowerMarksBody());
}

class _TowerMarksBody extends ConsumerStatefulWidget {
  const _TowerMarksBody();

  @override
  ConsumerState<_TowerMarksBody> createState() => _TowerMarksBodyState();
}

class _TowerMarksBodyState extends ConsumerState<_TowerMarksBody> {
  /// 0 unlocks, 1 perks, 2 looks.
  int _tab = 0;

  static const _groups = <(String, Set<TowerUnlockKind>)>[
    ('tower_group_peoples', {TowerUnlockKind.profession}),
    ('tower_group_clans', {TowerUnlockKind.clan}),
    ('tower_group_kit', {TowerUnlockKind.startDie, TowerUnlockKind.startItem}),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paper = theme.textTheme.apply(
      bodyColor: inkOnPaper,
      displayColor: inkOnPaper,
    );
    final progress =
        (ref.watch(towerProvider).value ?? const TowerState()).progress;
    final counts = towerMarksCounts(progress);

    // An unlock that needs another bought first says which, under its name.
    bool waits(TowerUnlock u) =>
        !progress.unlocked.contains(u.id) &&
        u.needs != null &&
        !progress.unlocked.contains(u.needs);

    Widget unlockRow(TowerUnlock u) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Opacity(
            opacity: waits(u) ? 0.55 : 1,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // The first unlock's price does not last: a tap on the row says
              // so (#1744), as a tap on a shut perk says why.
              onTap: progress.firstUnlockPriceOn(u)
                  ? () => ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                          content: Text(tr(ref, 'tower_unlock_price_note'))),
                    )
                  : null,
              child: InkPaperPanel(
                key: Key('tower_unlock_${u.id}'),
                wear: false,
                padding: const EdgeInsets.fromLTRB(46, 16, 20, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(ref, 'tower_unlock_${u.id}'),
                            style: paper.bodyMedium,
                          ),
                          if (waits(u))
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                '${tr(ref, 'tower_unlock_first')}'
                                '${tr(ref, 'tower_unlock_${u.needs}').replaceAll(RegExp(r'[.]$'), '')}',
                                key: Key('tower_unlock_first_${u.id}'),
                                style:
                                    paper.bodySmall?.copyWith(color: inkGrey),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (progress.unlocked.contains(u.id))
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check, size: IconSize.s16),
                          const SizedBox(width: 4),
                          Text(tr(ref, 'tower_owned')),
                        ],
                      )
                    else
                      TowerBuyButton(
                        key: Key('tower_buy_${u.id}'),
                        ref: ref,
                        cost: progress.unlockCost(u),
                        can: progress.canBuy(u.id),
                        onBuy: () => ref.read(towerProvider.notifier).buy(u.id),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: FitTitle(tr(ref, 'tower_marks_title')),
        actions: const [FeedbackSlot()],
      ),
      body: InkSnowBehind(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // The marks in hand, on paper (Art's wide frame).
              InkPaperPanel(
                child: Row(
                  children: [
                    PixelIcon(ItemIcons.pathFor('marks'), size: IconSize.s32),
                    const SizedBox(width: 8),
                    Text(
                      '${progress.marks}',
                      key: const Key('tower_marks_balance'),
                      style: paper.headlineMedium?.copyWith(
                        fontFamily: InkFonts.display,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        tr(ref, 'tower_marks_name'),
                        style: paper.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              TowerMarksTabs(
                tab: _tab,
                onTab: (i) => setState(() => _tab = i),
                // A tab lights only when something on it can be bought now.
                lit: counts.unlocks,
                litPerks: counts.perks,
                litLooks: counts.looks,
              ),
              if (_tab == 1) const TowerPerksTab(),
              if (_tab == 2) const TowerLooksTab(),
              if (_tab == 3) TowerClansTab(progress: progress),
              if (_tab == 0 && progress.treeFull)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    tr(ref, 'tower_tree_full'),
                    key: const Key('tower_tree_full'),
                    style: theme.textTheme.bodyMedium?.copyWith(color: inkGrey),
                  ),
                ),
              if (_tab == 0) ...[
                // A group the shop sells nothing of shows no heading (#1740).
                // What is not owned first; what is owned folds under one line.
                for (final (labelKey, kinds) in _groups)
                  if (towerUnlocks.any(
                    (u) =>
                        !progress.unlocked.contains(u.id) &&
                        kinds.contains(u.kind) &&
                        towerUnlockOffered(
                          u,
                          on: towerClansOpenOn,
                          callings: towerCallingsOpenOn,
                        ),
                  )) ...[
                    InkLabel(tr(ref, labelKey)),
                    for (final u in towerUnlocks.where(
                      (u) =>
                          !progress.unlocked.contains(u.id) &&
                          kinds.contains(u.kind) &&
                          towerUnlockOffered(
                            u,
                            on: towerClansOpenOn,
                            callings: towerCallingsOpenOn,
                          ),
                    ))
                      unlockRow(u),
                  ],
                if (towerUnlocks.any(
                  (u) =>
                      progress.unlocked.contains(u.id) &&
                      towerUnlockOffered(
                        u,
                        on: towerClansOpenOn,
                        callings: towerCallingsOpenOn,
                      ),
                ))
                  Theme(
                    data: theme.copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      key: const Key('tower_owned_fold'),
                      tilePadding: EdgeInsets.zero,
                      iconColor: inkPaper,
                      collapsedIconColor: inkPaper,
                      title: Text(
                        '${tr(ref, 'tower_owned')} \u00b7 ${towerUnlocks.where((u) => progress.unlocked.contains(u.id) && towerUnlockOffered(u, on: towerClansOpenOn, callings: towerCallingsOpenOn)).length}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: inkPaper,
                        ),
                      ),
                      children: [
                        for (final u in towerUnlocks.where(
                          (u) =>
                              progress.unlocked.contains(u.id) &&
                              towerUnlockOffered(
                                u,
                                on: towerClansOpenOn,
                                callings: towerCallingsOpenOn,
                              ),
                        ))
                          unlockRow(u),
                      ],
                    ),
                  ),
              ],
              // The record, quiet, at the foot (it left the head of the page).
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
                child: Text(
                  [
                    tr(
                      ref,
                      'tower_best',
                    ).replaceAll('{n}', '${progress.bestFloor}'),
                    tr(ref, 'tower_runs_line')
                        .replaceAll('{r}', '${progress.runs}')
                        .replaceAll('{w}', '${progress.wins}'),
                  ].join(' \u00b7 '),
                  key: const Key('tower_record_line'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: inkGrey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
