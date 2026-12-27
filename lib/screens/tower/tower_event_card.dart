// The Tower's floor events on the floor screen (floor events PR 1, Core's
// towerEventOf): the setback's test with its odds, the rival's condition, how
// the last event ended, and the line of a floor met again. Core's figures are
// shown as they are: the odds are TowerEventView.chance and the roll line the
// roll Core rolled, so the two can never read differently.
import '../../widgets/weather_holes.dart' show NoWeather;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_event_outcomes.dart' show towerCheckResultOf;
import '../../data/tower/tower_clan_rank.dart'
    show towerClanBargainRank, towerClanParleyEdge, towerClanParleyRank;
import '../../data/tower/tower_events.dart';
import '../../data/tower/tower_fresh.dart' show TowerBargainDeal;
import '../../data/tower/tower_mastery.dart' show towerBargainClans;
import '../../widgets/d20_roll.dart';
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/motion.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_kit.dart' show InkBar, InkButton;
import 'ink/ink_palette.dart';
import 'tower_clan_rank_view.dart' show towerClanLead;
import 'tower_providers.dart' show towerProvider;
import 'tower_rival_reason.dart';
import '../../widgets/ink_chip.dart';
import '../../widgets/ink_panel.dart';
import '../../utils/pixel_icons/pixel_icon.dart';
import '../../widgets/pixel_glyph.dart';
import '../../data/tower/tower_tables.dart' show towerSalveShare;
import 'tower_peaceful_cards.dart'
    show TowerBargainCard, TowerMerchantRoom, TowerParleyCard, TowerStallItem;

/// The card of [view]'s event, or nothing when its floor holds none (a floor
/// met again, or one shown only for its last result).
class TowerEventCard extends ConsumerWidget {
  const TowerEventCard(
    this.view, {
    super.key,
    this.bagFull = false,
    this.onShortcut,
    this.onParley,
    this.onBuy,
    this.onLeaveStore,
    this.onBargain,
    this.onFace,
    this.storeMenu,
    this.atFire = false,
    this.foeId,
  });

  final TowerEventView view;

  /// A store by a bonfire (the Descent's): the keeper is the one by the fire.
  final bool atFire;

  /// The potion bag is full: a pass drinks the potion at once.
  final bool bagFull;

  /// A shortcut's choice: true takes the stair, false the door. The card
  /// shows its two buttons while the choice is open and this is given.
  final void Function(bool take)? onShortcut;

  /// A parley's choice: true talks, false fights.
  final void Function(bool talk)? onParley;

  /// The merchant's Buy (the stock's id) and Leave, and the bargain's choice
  /// (true takes it).
  final void Function(String id)? onBuy;
  final VoidCallback? onLeaveStore;
  final void Function(bool accept)? onBargain;

  /// The merchant's goods as a menu of pop-ins (TowerStoreMenu); null keeps
  /// the stall's buy-button rows.
  final Widget? storeMenu;

  /// The setback's check waiting (the event modal): Face it rolls it.
  final VoidCallback? onFace;

  /// The floor's first foe, whose figure the parley card shows for a clan
  /// with no picture of its own.
  final String? foeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      NoWeather(child: _build(context, ref));

  Widget _build(BuildContext context, WidgetRef ref) {
    // Clan rank (a trial): the ranks this climb keeps, for the greetings and
    // the gold strips of the clan's own cards.
    final ranks = ref.watch(
          towerProvider.select((s) {
            final run = s.value?.run;
            return run != null && run.clanRank ? run.clanRanks : null;
          }),
        ) ??
        const <String, int>{};
    // A Green Descent's merchant and Bargains say the way down (#1760).
    final descent = ref.watch(
      towerProvider.select((s) => s.value?.run?.isDescent ?? false),
    );
    switch (view.kind) {
      case TowerEventKind.test:
        return _TestCard(view, bagFull, onFace);
      case TowerEventKind.rival:
        return _RivalCard(view);
      case TowerEventKind.shortcut:
        return _ShortcutCard(view, onShortcut);
      // The parley: the guardian's card until the choice is made (a failed
      // talk reads in the result line, a fight chosen needs no card).
      case TowerEventKind.parley:
        if (view.accepted != null) return const SizedBox.shrink();
        return TowerParleyCard(
          ability: view.ability ?? 'charisma',
          dc: view.dc ?? 10,
          modifier: view.modifier ?? 0,
          chance: view.chance ?? 0,
          landsOn: view.landsOn ?? view.floor + 1,
          clanId: view.clanId,
          oathPass: view.oathPass ?? false,
          foeId: foeId,
          lead: towerClanLead(
            ref,
            ranks,
            view.clanId,
            'guardian',
            edge: tr(
              ref,
              'tower_clan_parley_edge',
            ).replaceAll('{n}', '$towerClanParleyEdge'),
            edgeRank: towerClanParleyRank,
          ),
          onTalk: onParley == null ? null : () => onParley!(true),
          onFight: onParley == null ? null : () => onParley!(false),
        );
      // The merchant's stall while its store is open (Leave closes it; the
      // next fight does too), and the bargain until it is chosen (a chosen
      // one reads in the result line).
      case TowerEventKind.merchant:
        if (!view.storeOpen) return const SizedBox.shrink();
        return TowerMerchantRoom(
          descent: descent,
          wallet: view.wallet ?? 0,
          stranger: view.stranger,
          rare: view.rareKeeper?.name,
          keeper: view.keeper,
          atFire: atFire,
          // The Hooded Stranger (rules 19) and the rare merchants (rules 23)
          // are no clan's: no half price, no clan's lead.
          clanId: view.stranger || view.rareKeeper != null ? null : view.clanId,
          lead: view.stranger || view.rareKeeper != null
              ? null
              : towerClanLead(ref, ranks, view.clanId, 'merchant'),
          discount: view.discount ?? false,
          stock: [
            for (final item in [...?view.stock, if (view.boon case final b?) b])
              TowerStallItem(
                id: item.id,
                iconId: switch (item.kind) {
                  TowerStockKind.salve => 'salve',
                  TowerStockKind.potions => 'potion_bundle',
                  _ => null,
                },
                icon: switch (item.kind) {
                  TowerStockKind.salve => Icons.healing,
                  TowerStockKind.boon => Icons.auto_awesome_outlined,
                  _ => Icons.local_drink_outlined,
                },
                glyph: item.kind == TowerStockKind.boon
                    ? PixelGlyphs.towerBoon32
                    : null,
                price: item.price,
                // The salve's text says a share of the health, not points.
                amount: item.kind == TowerStockKind.salve
                    ? (towerSalveShare * 100).round()
                    : item.amount,
                bought: item.bought,
                affordable: item.affordable,
              ),
          ],
          onBuy: onBuy,
          onLeave: onLeaveStore,
          menu: storeMenu,
        );
      case TowerEventKind.bargain:
        if (view.accepted != null) return const SizedBox.shrink();
        return TowerBargainCard(
          descent: descent,
          maxHealthCost: view.maxHealthCost ?? 0,
          stat: view.stat ?? 'strength',
          deal: view.deal,
          dealCost: view.dealCost ?? 0,
          dealGain: view.dealGain ?? 0,
          healthFull: view.healthFull,
          lead: towerClanLead(
            ref,
            ranks,
            towerBargainClans[view.deal?.name ?? 'tally'],
            'bargain',
            // The Courtier's cost is his Hex, never lowered by the rank.
            edge: view.deal == TowerBargainDeal.courtier
                ? null
                : tr(ref, 'tower_clan_bargain_edge'),
            edgeRank: towerClanBargainRank,
          ),
          onAccept: onBargain == null ? null : () => onBargain!(true),
          onRefuse: onBargain == null ? null : () => onBargain!(false),
        );
      case null:
        return const SizedBox.shrink();
    }
  }
}

/// The setback ahead, one line on the floor before its fight: the test, d20
/// plus the modifier against the difficulty, and the chance. It rolls when the
/// climb goes on, in the event modal.
class TowerEventRecap extends ConsumerWidget {
  const TowerEventRecap(this.view, {super.key});

  final TowerEventView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modifier = view.modifier ?? 0;
    final text = tr(ref, 'tower_event_recap_test')
        .replaceAll('{ability}', tr(ref, '${view.ability}_label'))
        .replaceAll('{mod}', modifier >= 0 ? '+$modifier' : '$modifier')
        .replaceAll('{dc}', '${view.dc ?? 0}')
        .replaceAll('{pct}', '${((view.chance ?? 0) * 100).round()}');
    return Row(
      key: const Key('tower_event_recap'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PixelIcon(
          'assets/visuals/tower_icons/tag_dice.png',
          size: IconSize.s16,
          fallback: Icon(
            Icons.casino_outlined,
            size: IconSize.s16,
            color: inkPaper,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: inkPaper),
          ),
        ),
      ],
    );
  }
}

/// Art's picture of an event ('rival', 'setback' or 'shortcut': 96 x 64 art
/// pixels drawn at 2x, whole pixels), above its card's tag.
class TowerEventVignette extends StatelessWidget {
  const TowerEventVignette(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    // On a short screen (360 x 640) the picture gives its room to the words,
    // so less of them scroll above the pinned answers (consistency PR 5).
    if (towerEventPinned(context)) {
      return const SizedBox.shrink();
    }
    const w = 192.0, h = 128.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border.all(color: inkSlate)),
          child: Image.asset(
            'assets/visuals/tower_ink/event_$name.png',
            key: Key('tower_event_vignette_$name'),
            width: w,
            height: h,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
            errorBuilder: (_, __, ___) => const SizedBox(width: w, height: h),
          ),
        ),
      ),
    );
  }
}

class TowerEventTag extends StatelessWidget {
  const TowerEventTag(this.glyph, this.text, this.color, {super.key});

  /// Art's picture of the event (its own colours; [color] tints the words).
  final PixelGlyphs glyph;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Art drew them dark on paper: they sit on a paper chip, as the cards'
        // badges do.
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: inkPaper,
            borderRadius: BorderRadius.circular(2),
          ),
          child: PixelGlyph(glyph, size: IconSize.s24, color: inkOnPaper),
        ),
        const SizedBox(width: 8),
        // A long word (French: POURPARLERS) beside a figure shrinks to the
        // room it has instead of running past the card.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              text.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: color,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The height under which an event's answers are pinned: the room the app
/// has between the phone's status bar and its navigation bar.
const double towerEventPinBelow = 700;

/// The room the app is drawn in, between the phone's bars, in logical
/// pixels. Read from the view: a SafeArea above zeroes MediaQuery's padding
/// but not the screen's size, so the size alone counts the bars as room.
double towerRoomHeight(BuildContext context) {
  final view = View.of(context);
  return (view.physicalSize.height - view.padding.top - view.padding.bottom) /
      view.devicePixelRatio;
}

/// Whether an event's answers are pinned (see [towerEventPinBelow]).
bool towerEventPinned(BuildContext context) =>
    towerRoomHeight(context) < towerEventPinBelow;

/// The event to choose, on a short screen (consistency PR 5, the user's rule
/// of pinned buttons): its answers stay at the sheet's foot with their odds
/// and outcomes, and the words above scroll under a fade. Set by the modal.

class TowerEventPin extends InheritedWidget {
  const TowerEventPin({super.key, this.lead, required super.child});

  /// The sheet's own line (choose your way), which scrolls with the words
  /// instead of standing above them.
  final Widget? lead;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TowerEventPin>() != null;

  static Widget? leadOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TowerEventPin>()?.lead;

  @override
  bool updateShouldNotify(TowerEventPin oldWidget) => false;
}

/// An event card's answers (one or two choice blocks), which stay at the
/// sheet's foot while the words above scroll ([TowerEventPin]).
abstract interface class TowerPinnedChoice {}

/// Where an event card's pinned foot starts when its answer is not a choice
/// block (the setback's odds, outcomes and its one button).
class TowerPinHere extends SizedBox implements TowerPinnedChoice {
  const TowerPinHere({super.key}) : super.shrink();
}

/// An event card's padding: tighter when its answers are pinned.
EdgeInsets towerEventPad(BuildContext context) => TowerEventPin.of(context)
    ? const EdgeInsets.all(8)
    : const EdgeInsets.all(12);

/// An event card's column: as it is, or under [TowerEventPin] the words up to
/// its first answer in a scroll with a fade, its answers pinned below.
Widget towerEventColumn(BuildContext context, List<Widget> words) {
  final lead = TowerEventPin.leadOf(context);
  final children = [
    if (lead != null) ...[lead, const SizedBox(height: 6)],
    ...words,
  ];
  final at = TowerEventPin.of(context)
      ? children.indexWhere((w) => w is TowerPinnedChoice)
      : -1;
  if (at <= 0) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Flexible(
        child: TowerScrollFade(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children.sublist(0, at),
          ),
        ),
      ),
      ...children.sublist(at),
    ],
  );
}

/// [child] scrolling, its edges fading where there is more to read (a
/// visible sign that the words go on).
class TowerScrollFade extends StatefulWidget {
  const TowerScrollFade({super.key, required this.child});

  final Widget child;

  @override
  State<TowerScrollFade> createState() => _TowerScrollFadeState();
}

class _TowerScrollFadeState extends State<TowerScrollFade> {
  final _scroll = ScrollController();
  bool _above = false, _below = false;

  void _measure() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    final above = p.pixels > 1;
    final below = p.pixels < p.maxScrollExtent - 1;
    if (above != _above || below != _below) {
      setState(() {
        _above = above;
        _below = below;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_measure);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measure();
    });
    return ShaderMask(
      key: const Key('tower_event_scroll_fade'),
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        final edge = (20 / rect.height).clamp(0.0, 0.3);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, edge, 1 - edge, 1],
          colors: [
            _above ? Colors.transparent : Colors.black,
            Colors.black,
            Colors.black,
            _below ? Colors.transparent : Colors.black,
          ],
        ).createShader(rect);
      },
      child: SingleChildScrollView(
        key: const Key('tower_event_scroll'),
        controller: _scroll,
        child: widget.child,
      ),
    );
  }
}

/// One choice of an event card: its button, then under it what it asks and
/// what it leads to ([pre] the stat and odds, [lines] the outcomes), so each
/// button says for itself what it does, costs and risks.
class TowerChoiceBlock extends StatelessWidget implements TowerPinnedChoice {
  const TowerChoiceBlock({
    super.key,
    required this.button,
    this.pre = const [],
    this.lines = const [],
  });

  final Widget button;
  final List<Widget> pre, lines;

  @override
  Widget build(BuildContext context) => NoWeather(child: _build(context));

  Widget _build(BuildContext context) {
    // Pinned on a short screen, the blocks sit closer (consistency PR 5).
    final pin = TowerEventPin.of(context);
    return Container(
      margin: EdgeInsets.only(top: pin ? 6 : 10),
      padding: pin
          ? const EdgeInsets.fromLTRB(8, 8, 8, 6)
          : const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        border: Border.all(color: inkSlate),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: double.infinity, child: button),
          if (pre.isNotEmpty) const SizedBox(height: 8),
          ...pre,
          ...lines,
        ],
      ),
    );
  }
}

class TowerEventOutcome extends StatelessWidget {
  const TowerEventOutcome(
    this.icon,
    this.color,
    this.label,
    this.text, {
    super.key,
    this.glyph,
  });

  final IconData icon;

  /// Art's picture in place of [icon], when it has one.
  final PixelGlyphs? glyph;
  final Color color;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (glyph case final g?)
            PixelGlyph(g, size: IconSize.s24)
          else
            Icon(icon, size: IconSize.s16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label  ',
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                  ),
                  TextSpan(text: text, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TestCard extends ConsumerWidget {
  const _TestCard(this.view, this.bagFull, this.onFace);

  final TowerEventView view;
  final bool bagFull;
  final VoidCallback? onFace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ability = tr(ref, '${view.ability}_label').toLowerCase();
    final chance = view.chance ?? 0;
    final modifier = view.modifier ?? 0;
    final dc = view.dc ?? 0;
    String sub(String key, Map<String, Object> values) {
      var text = tr(ref, key);
      values.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
      return text;
    }

    final signed = modifier >= 0 ? '+$modifier' : '$modifier';
    return InkPanel(
      key: const Key('tower_event_test'),
      lit: true,
      padding: towerEventPad(context),
      child: towerEventColumn(context, [
        const TowerEventVignette('setback'),
        TowerEventTag(
          PixelGlyphs.towerSetback,
          tr(ref, 'tower_event_trial'),
          inkRed,
        ),
        const SizedBox(height: 6),
        Text(
          sub('tower_event_test_title', {'ability': ability}),
          style: theme.textTheme.titleMedium?.copyWith(
            fontFamily: InkFonts.display,
          ),
        ),
        Text(
          tr(ref, 'tower_event_test_body_${view.ability}'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        if (onFace != null) const TowerPinHere(),
        Row(
          children: [
            Text(
              '${(chance * 100).round()}%',
              key: const Key('tower_event_chance'),
              style: theme.textTheme.headlineSmall?.copyWith(color: inkPaper),
            ),
            const SizedBox(width: 10),
            Expanded(child: InkBar(value: chance, height: 8)),
          ],
        ),
        Text(
          '${tr(ref, '${view.ability}_label')} · '
          '${sub('tower_event_chance', {'mod': signed, 'dc': dc})}',
          style: theme.textTheme.bodySmall,
        ),
        if ((view.picksBeforeCheck ?? 0) > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              sub(
                view.picksBeforeCheck == 1
                    ? 'tower_event_picks_note_one'
                    : 'tower_event_picks_note',
                {'n': view.picksBeforeCheck!},
              ),
              key: const Key('tower_event_picks_note'),
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        TowerEventOutcome(
          Icons.check_circle_outline,
          inkPaper,
          tr(ref, 'tower_event_pass'),
          tr(ref, 'tower_event_pass_text_${view.ability}') +
              (bagFull ? ' ${tr(ref, 'tower_event_pass_full')}' : ''),
        ),
        TowerEventOutcome(
          Icons.south,
          inkRed,
          tr(ref, 'tower_event_fail'),
          sub('tower_event_fail_text_${view.ability}', {
            'n': view.fallTo ?? view.floor,
          }),
        ),
        const SizedBox(height: 6),
        Text(
          sub(
            view.setbacksLeft == 1
                ? 'tower_event_left_one'
                : 'tower_event_left',
            {'n': view.setbacksLeft},
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (onFace != null) ...[
          const SizedBox(height: 10),
          InkButton(
            buttonKey: const Key('tower_event_face'),
            label: tr(ref, 'tower_event_face'),
            onPressed: onFace,
            primary: true,
          ),
        ],
      ]),
    );
  }
}

/// The shortcut offered before a floor's fight: the stair (a tougher fight,
/// floors skipped, a loss ends the run) or the door (the floor as it is).
/// Taken, it shows as a line; declined, nothing.
class _ShortcutCard extends ConsumerWidget {
  const _ShortcutCard(this.view, this.onChoose);

  final TowerEventView view;
  final void Function(bool take)? onChoose;

  List<Widget> _stairLines(
    WidgetRef ref,
    String Function(String) sub,
    int skip,
  ) =>
      [
        TowerEventOutcome(
          Icons.north,
          inkPaper,
          tr(ref, 'tower_event_shortcut_win'),
          sub(
            skip == 1
                ? 'tower_event_shortcut_win_one'
                : 'tower_event_shortcut_win_many',
          ),
        ),
        TowerEventOutcome(
          Icons.south,
          inkRed,
          tr(ref, 'tower_event_shortcut_lose'),
          tr(ref, 'tower_event_shortcut_lose_text'),
        ),
      ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final skip = view.skip ?? 1;
    final landsOn = view.landsOn ?? view.floor + skip + 1;
    if (view.accepted == false) return const SizedBox.shrink();
    if (view.accepted ?? false) {
      return InkPanel(
        key: const Key('tower_event_shortcut_taken'),
        lit: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PixelGlyph(PixelGlyphs.towerShortcut, size: IconSize.s24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                tr(ref, 'tower_event_shortcut_taken'),
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }
    String sub(String key) => tr(ref, key)
        .replaceAll('{a}', '${view.floor + 1}')
        .replaceAll('{b}', '${landsOn - 1}')
        .replaceAll('{to}', '$landsOn');
    return InkPanel(
      key: const Key('tower_event_shortcut'),
      lit: true,
      padding: towerEventPad(context),
      child: towerEventColumn(context, [
        const TowerEventVignette('shortcut'),
        TowerEventTag(
          PixelGlyphs.towerShortcut,
          tr(ref, 'tower_event_shortcut'),
          inkPaper,
        ),
        const SizedBox(height: 6),
        Text(
          tr(ref, 'tower_event_shortcut_title'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontFamily: InkFonts.display,
          ),
        ),
        Text(
          tr(ref, 'tower_event_shortcut_body'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          tr(
            ref,
            (view.elite ?? false)
                ? 'tower_event_shortcut_elite'
                : 'tower_event_shortcut_pack',
          ),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        // The tougher fight, marked as on the foes' own panels (an Elite, or
        // a pack made an Elite pack).
        if ((view.elite ?? false) || (view.elitePack ?? false)) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: InkChip(
              tr(ref, 'tower_floor_elite'),
              key: const Key('tower_event_shortcut_elite_chip'),
              color: inkPaper,
              dense: true,
            ),
          ),
        ],
        if (onChoose != null) ...[
          // The stair and the door, each with its own outcome under it.
          TowerChoiceBlock(
            button: FilledButton(
              key: const Key('tower_shortcut_take'),
              onPressed: () => onChoose!(true),
              child: Text(tr(ref, 'tower_event_shortcut_take')),
            ),
            lines: _stairLines(ref, sub, skip),
          ),
          TowerChoiceBlock(
            button: OutlinedButton(
              key: const Key('tower_shortcut_decline'),
              onPressed: () => onChoose!(false),
              child: Text(tr(ref, 'tower_event_shortcut_decline')),
            ),
            lines: [
              TowerEventOutcome(
                Icons.check,
                inkPaper,
                tr(ref, 'tower_event_shortcut_door_text'),
                '',
              ),
            ],
          ),
        ] else
          ..._stairLines(ref, sub, skip),
      ]),
    );
  }
}

/// After a won shortcut's fight, above the cards: where the run goes next.
class TowerShortcutWonLine extends ConsumerWidget {
  const TowerShortcutWonLine(this.view, {super.key});

  final TowerEventView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return InkPanel(
      key: const Key('tower_event_shortcut_won'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.north, size: IconSize.s16, color: inkPaper),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tr(
                ref,
                'tower_event_shortcut_won',
              ).replaceAll('{to}', '${view.landsOn}'),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _RivalCard extends ConsumerWidget {
  const _RivalCard(this.view);

  final TowerEventView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    String sub(String key, Map<String, Object> values) {
      var text = tr(ref, key);
      values.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
      return text;
    }

    return InkPanel(
      key: const Key('tower_event_rival'),
      lit: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TowerEventVignette('rival'),
          TowerEventTag(
            PixelGlyphs.towerRival,
            tr(ref, 'tower_event_rival'),
            inkPaper,
          ),
          const SizedBox(height: 6),
          Text(
            tr(ref, 'tower_event_rival_title'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: InkFonts.display,
            ),
          ),
          Text(
            sub('tower_event_rival_body', {'n': view.floor + 1}),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const TowerRivalWhy(),
          TowerEventOutcome(
            Icons.timer_outlined,
            inkPaper,
            sub('tower_event_rival_win', {'n': view.rounds ?? 3}),
            sub('tower_event_rival_win_text', {
              'n': view.landsOn ?? view.floor + 2,
            }),
            glyph: PixelGlyphs.towerTimer,
          ),
          TowerEventOutcome(
            Icons.arrow_forward,
            theme.colorScheme.onSurfaceVariant,
            tr(ref, 'tower_event_rival_slow'),
            tr(ref, 'tower_event_rival_slow_text'),
          ),
        ],
      ),
    );
  }
}

/// How the last event ended, and where the run now stands.
///
/// A check (a setback, a parley) plays the real d20 first: it tumbles, lands on
/// the roll with the bonus, the total and the DC beside it, and only then do
/// the verdict and the result line show. Reduce motion sets the die down at
/// once, as the die does everywhere.
/// The line of a Bargain taken or refused: its character's own when Narrative
/// wrote it, else the generic one.
String _bargainLineKey(WidgetRef ref, TowerBargainDeal? deal, bool taken) {
  final generic = 'tower_event_bargain_${taken ? 'taken' : 'refused'}';
  if (deal == null || deal == TowerBargainDeal.tally) return generic;
  final own = 'tower_event_bargain_${deal.name}_${taken ? 'taken' : 'refused'}';
  return tr(ref, own) == own ? generic : own;
}

class TowerEventResultLine extends ConsumerStatefulWidget {
  const TowerEventResultLine(
    this.result, {
    super.key,
    this.rolls = true,
    this.onShown,
    this.deal,
  });

  final TowerEventResult result;

  /// The Bargain's character (a bargain's result): its own line when taken or
  /// refused, the Tally-Clerk's the generic one.
  final TowerBargainDeal? deal;

  /// The d20 tumbles (a result just made); false sets it down at once (a
  /// result read back on Continue climb: rolled once, never seemingly again).
  final bool rolls;

  /// Called once the die has landed after its tumble.
  final VoidCallback? onShown;

  @override
  ConsumerState<TowerEventResultLine> createState() =>
      _TowerEventResultLineState();
}

class _TowerEventResultLineState extends ConsumerState<TowerEventResultLine> {
  late bool _landed = widget.result.roll == null ||
      !widget.rolls ||
      WidgetsBinding
          .instance.platformDispatcher.accessibilityFeatures.disableAnimations;

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final ref = this.ref;
    final theme = Theme.of(context);
    final check = towerCheckResultOf(result);
    // A slip on the same floor is a failure too: the mark follows the roll.
    final failed = !result.passed;
    final fell = failed && result.kind == TowerEventKind.test;
    final skipped = result.to > result.from + 1;
    final color = failed ? inkRed : inkPaper;
    String sub(String key) => tr(ref, key)
        .replaceAll('{from}', '${result.from}')
        .replaceAll('{to}', '${result.to}')
        .replaceAll('{skipped}', '${result.from + 1}')
        .replaceAll('{paid}', '${result.paid}');
    final headline = switch ((result.kind, result.passed)) {
      (TowerEventKind.test, false) => sub(
          result.to == result.from
              ? 'tower_event_fell_same'
              : 'tower_event_fell',
        ),
      (TowerEventKind.test, true) => sub(
          'tower_event_held_${towerSetbackAbilityOf(result.from)}',
        ),
      (TowerEventKind.rival, true) => sub('tower_event_outran'),
      (TowerEventKind.rival, false) => sub('tower_event_rival_lost'),
      // A lost shortcut ends the run, so only a won one shows here.
      (TowerEventKind.shortcut, _) => sub('tower_event_shortcut_landed'),
      (TowerEventKind.parley, false) => sub('tower_event_parley_failed'),
      // No roll: the guardian knew the oath.
      (TowerEventKind.parley, true) => sub(
          result.roll == null
              ? 'tower_event_parley_sworn'
              : 'tower_event_parley_passed',
        ),
      (TowerEventKind.merchant, _) => sub('tower_event_merchant_paid'),
      (TowerEventKind.bargain, final taken) => sub(
          _bargainLineKey(ref, widget.deal, taken),
        ),
    };
    final rolled = result.roll == null
        ? null
        : tr(
            ref,
            result.kind == TowerEventKind.test
                ? 'tower_event_rolled_against'
                : 'tower_event_rolled',
          )
            .replaceAll('{roll}', '${result.roll}')
            .replaceAll('{total}', '${result.total}')
            .replaceAll('{dc}', '${towerSetbackDcOf(result.from)}');
    final signedMod = check == null
        ? ''
        : (check.modifier >= 0
            ? '+ ${check.modifier}'
            : '- ${-check.modifier}');
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          result.kind == TowerEventKind.shortcut
              ? Icons.north
              : failed
                  ? (fell ? Icons.south : Icons.close)
                  : (skipped ? Icons.north : Icons.check),
          color: color,
          size: IconSize.s16,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The stair's notes (taken, won, landed) share one face.
              Text(
                headline,
                style: result.kind == TowerEventKind.shortcut
                    ? theme.textTheme.bodyMedium
                    : theme.textTheme.titleSmall?.copyWith(color: color),
              ),
              if (rolled != null)
                Text(
                  rolled,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (fell)
                Text(
                  tr(ref, 'tower_event_nothing_again'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    return InkPanel(
      key: const Key('tower_event_result'),
      child: check == null
          ? row
          : Column(
              children: [
                D20Roll(
                  key: const Key('tower_event_d20'),
                  roll: check.roll,
                  success: result.passed,
                  size: 110,
                  // Rolled once: a result read back is set down.
                  rolling: widget.rolls,
                  onLanded: () {
                    if (mounted) setState(() => _landed = true);
                    widget.onShown?.call();
                  },
                ),
                // The roll, the bonus, the total and the DC, once it lands.
                AnimatedOpacity(
                  opacity: _landed ? 1 : 0,
                  duration: Motion.base,
                  child: Column(
                    children: [
                      Text(
                        tr(ref, 'tower_event_roll_line')
                            .replaceAll('{roll}', '${check.roll}')
                            .replaceAll('{mod}', signedMod)
                            .replaceAll('{total}', '${check.total}')
                            .replaceAll('{dc}', '${check.dc}'),
                        key: const Key('tower_event_roll_line'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: color,
                        ),
                      ),
                      Text(
                        tr(
                          ref,
                          result.passed
                              ? 'tower_event_passed'
                              : 'tower_event_failed',
                        ).toUpperCase(),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: color,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      row,
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

/// The line of a floor met again: it pays nothing.
class TowerRevisitLine extends ConsumerWidget {
  const TowerRevisitLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return InkPanel(
      key: const Key('tower_event_revisit'),
      dim: true,
      child: Row(
        children: [
          const PixelGlyph(PixelGlyphs.towerHistory, size: IconSize.s24),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tr(ref, 'tower_event_nothing'),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
