// The Tower's door step (rules 12, Core's tower_doors.dart; the user's
// design of 1 December 2026): on a fork's landing, before the floor's fight,
// three doors, each with its sign, its name and one line; a tap on one reads
// it, "Go through" takes it. The signs are shared with the rail's fork marks
// (tower_ladder.dart): a "?" for an Event, a coin for a Market, a flame for
// a Rest, a skull for an Elite (stand-ins until Art's four icons).
import '../../widgets/weather_holes.dart' show NoWeather;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_change.dart' show towerHealthOf, towerRestFillOf;
import '../../data/tower/tower_doors.dart';
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart' show towerRivalRounds;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../widgets/ability_radar.dart' show abilityAbbrevKey;
import '../../theme/palette.dart' show Palette;
import 'ink/ink_kit.dart' show InkButton;
import 'ink/ink_fight_marks.dart' show InkAbilityMark;
import 'ink/ink_palette.dart';
import 'ink/ink_weather.dart' show InkSeasonBehind;
import 'tower_door_signs.dart';
import 'tower_event_card.dart' show TowerEventResultLine;
import 'tower_floor_header.dart';
import 'tower_motion.dart';
import 'tower_offer_view.dart'
    show
        towerClanName,
        towerDoorNotice,
        towerDoorSlotClosed,
        towerDoorSlotOpened;
import 'tower_pinned_actions.dart';

/// A door's painted strip (Art's, 168 x 32 art pixels drawn at 2x), across the
/// top of its card with the 16 px sign as a stamp in the calm top-left corner.
/// The card is narrower than the strip on a small phone: the strip is cropped
/// evenly on both sides (Art left 36 art pixels of calm paper at each end).
class TowerDoorStrip extends StatelessWidget {
  const TowerDoorStrip(this.kind,
      {super.key, this.height = 64, this.alignment = Alignment.center});

  final TowerDoorKind kind;

  /// Shown height; below 64 the picture is cut at [alignment] while the sign
  /// keeps its corner.
  final double height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => SizedBox(
        key: Key('tower_door_strip_${kind.name}'),
        height: height,
        width: double.infinity,
        child: Stack(children: [
          Positioned.fill(
            child: ClipRect(
              child: OverflowBox(
                alignment: alignment,
                minWidth: 336,
                maxWidth: 336,
                minHeight: 64,
                maxHeight: 64,
                child: Image.asset(
                  'assets/visuals/tower_ink/door_strip_${kind.name}.png',
                  width: 336,
                  height: 64,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                  isAntiAlias: false,
                  excludeFromSemantics: true,
                  errorBuilder: (_, __, ___) =>
                      const SizedBox(width: 336, height: 64),
                ),
              ),
            ),
          ),
          Positioned(
            left: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                  color: inkBlack, border: Border.all(color: inkSlate)),
              child: TowerDoorIcon(kind),
            ),
          ),
        ]),
      );
}

/// A door's sign in a small black box (the card's left side).
class TowerDoorSign extends StatelessWidget {
  const TowerDoorSign(this.kind, {super.key, this.size = 40});

  final TowerDoorKind kind;
  final double size;

  @override
  Widget build(BuildContext context) => NoWeather(child: _build(context));

  Widget _build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: inkBlack, border: Border.all(color: inkSlate, width: 2)),
        child: TowerDoorIcon(kind, scale: 2),
      );
}

/// A door's name in the reader's language (Narrative's: "Trial", "Parley",
/// "Merchant").
String towerDoorName(WidgetRef ref, TowerDoorOption door) =>
    tr(ref, 'tower_door_${door.id}');

/// A door's flavour line (Narrative's).
String towerDoorLine(WidgetRef ref, TowerDoorOption door) =>
    tr(ref, 'tower_door_${door.id}_line');

/// The figures of a door, from Core's numbers as they are (the odds, the
/// guardian's clan, the floor a win lands on, the heal, the extra coins);
/// empty for a door with none (a merchant, a bargain).
String towerDoorFigures(WidgetRef ref, TowerDoorOption door) {
  if (door.kind == TowerDoorKind.market) return '';
  // At full health a Rest or a Shrine heals nothing and says so; the Shrine
  // still lifts the Hex when there is one (#1946).
  final key = switch (door.kind) {
    TowerDoorKind.shrine when door.heal == 0 && door.liftsHex =>
      'tower_door_figure_shrine_full_hex',
    TowerDoorKind.rest ||
    TowerDoorKind.shrine when door.heal == 0 =>
      'tower_door_figure_rest_full',
    _ => 'tower_door_figure_${door.id}',
  };
  final line = tr(ref, key);
  if (line == key) return '';
  final chance = door.chance == null ? '' : '${(door.chance! * 100).round()}';
  return line
      .replaceAll('{ability}',
          door.ability == null ? '' : tr(ref, abilityAbbrevKey(door.ability!)))
      .replaceAll('{chance}', chance)
      .replaceAll(
          '{clan}', door.clanId == null ? '' : towerClanName(ref, door.clanId!))
      .replaceAll('{to}', '${door.landsOn ?? ''}')
      .replaceAll('{rounds}', '$towerRivalRounds')
      .replaceAll('{n}', '${door.heal ?? ''}')
      .replaceAll('{coins}', '${door.coins ?? ''}');
}

/// The door step: the three doors of [run]'s fork, one chosen with a tap and
/// taken with the button ([onTake] gets its index).
class TowerDoorStep extends ConsumerStatefulWidget {
  const TowerDoorStep(
      {super.key,
      required this.run,
      required this.data,
      required this.onTake,
      this.bare = false});

  /// Less is more, round 2: the fire's bare page around the
  /// doors; one tap holds a door, Go through is pinned at the foot.
  final bool bare;

  final TowerRun run;
  final TowerData data;
  final void Function(int index) onTake;

  @override
  ConsumerState<TowerDoorStep> createState() => _TowerDoorStepState();
}

class _TowerDoorStepState extends ConsumerState<TowerDoorStep>
    with SingleTickerProviderStateMixin {
  int _held = -1;

  /// The last tap on a card, to read a double tap (the user's note 23: a double
  /// tap on a door takes it at once; one tap still selects it).
  int _tapped = -1;
  DateTime _tappedAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// A tap on card [i]: it is held; a second tap on the same card within
  /// [_doubleTap] takes it.
  void _tapCard(int i) {
    final now = DateTime.now();
    final again = _tapped == i && now.difference(_tappedAt) < _doubleTap;
    _tapped = i;
    _tappedAt = now;
    if (again && _taken < 0) {
      setState(() => _held = i);
      _take(i);
      return;
    }
    setState(() => _held = i);
  }

  static const Duration _doubleTap = Duration(milliseconds: 380);

  /// The door taken, while the step leaves: it stays, rises to the step's
  /// header and fades into it while the other doors fade (v2.10.120). The floor
  /// has already moved on; this view is the one the step switcher keeps for
  /// the length of the move.
  int _taken = -1;
  double _lift = 0;
  late final AnimationController _exit =
      AnimationController(vsync: this, duration: TowerMotion.step);
  final _column = GlobalKey();
  final _cards = <GlobalKey>[GlobalKey(), GlobalKey(), GlobalKey()];

  @override
  void initState() {
    super.initState();
    // The door page has a slot of its own for a clan's standing notice.
    towerDoorSlotOpened();
  }

  @override
  void dispose() {
    towerDoorSlotClosed();
    _exit.dispose();
    super.dispose();
  }

  /// The notice of a clan's standing, in one short line above the doors
  /// (it pushes them down; a tap closes it): it covers nothing, the way back
  /// and the floor included, and stops before the hero's portrait.
  Widget _notice(ThemeData theme) => ValueListenableBuilder<String?>(
      valueListenable: towerDoorNotice,
      builder: (context, note, _) => note == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(right: 72, bottom: 8),
              child: NoWeather(
                  child: GestureDetector(
                      key: const Key('tower_door_notice'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => towerDoorNotice.value = null,
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: inkBlack,
                              border: Border.all(color: inkSlate),
                              borderRadius: BorderRadius.circular(4)),
                          child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 7),
                              // One clan to a line, each line scaled down whole
                              // if it must be (never two clans squeezed in one).
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (final line in note.split('\n'))
                                      FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(line,
                                              maxLines: 1,
                                              softWrap: false,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(color: inkPaper))),
                                  ]))))),
            ));

  void _take(int index) {
    if (TowerMotion.read(context, ref).full) {
      final card = _cards[index].currentContext?.findRenderObject();
      final column = _column.currentContext?.findRenderObject();
      if (card is RenderBox && column is RenderBox) {
        _lift = card.localToGlobal(Offset.zero, ancestor: column).dy;
      }
      _taken = index;
      _exit.forward();
    }
    widget.onTake(index);
  }

  @override
  Widget build(BuildContext context) {
    final view = towerDoorViewOf(widget.run, widget.data);
    if (view == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    if (widget.bare) {
      // The three doors alone, Go through pinned at the foot (round 2): a
      // door taken cannot be undone, so a tap holds it first.
      return TowerPinnedActions(
        body: SingleChildScrollView(
          key: const Key('tower_door_step'),
          padding: const EdgeInsets.fromLTRB(8, 92, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _notice(theme),
              // What the last event gave when it lands on a fork (a rival
              // outrun: the floor skipped), said above the doors.
              if (widget.run.lastEvent case final r?
                  when r.to == view.floor && r.passed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TowerEventResultLine(r, rolls: false),
                ),
              // The fight after the doors holds an Elite, whichever door is
              // taken: one short line before the choice (the playtest: a
              // Cache before an Elite should warn).
              if (view.landingElite || view.landingElitePack)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _landingElite(view, theme),
                ),
              for (var i = 0; i < view.doors.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _card(view, i, 0),
              ],
            ],
          ),
        ),
        actions: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
          child: InkButton(
            buttonKey: const Key('tower_door_take'),
            primary: true,
            minWidth: MediaQuery.sizeOf(context).width - 48,
            height: 48,
            label: tr(ref, 'tower_door_take'),
            onPressed: _held < 0 ? null : () => _take(_held),
          ),
        ),
      );
    }
    return SingleChildScrollView(
      key: const Key('tower_door_step'),
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 24),
      child: AnimatedBuilder(
        animation: _exit,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_exit.value);
          // The others, the header and the button fade as the taken door goes.
          Widget quiet(Widget w) => _taken < 0
              ? w
              : Opacity(opacity: (1 - t * 1.6).clamp(0.0, 1.0), child: w);
          return Column(
            key: _column,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The floor's own header, the same on both sides of the move: it
              // stays still while the doors go and the step arrives.
              TowerFloorHeader(
                  run: widget.run,
                  floor: view.floor,
                  floorKey: const Key('tower_door_floor'),
                  extra: [
                    quiet(Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 14),
                      child: InkSeasonBehind(
                        minWidth: 0,
                        tight: true,
                        child: Text(tr(ref, 'tower_door_title'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ),
                    )),
                    // The fight after the doors holds an Elite: say so before
                    // the choice (the playtest: a Cache before an Elite should
                    // warn), bright on a soft dark ground over the bricks.
                    if (view.landingElite || view.landingElitePack)
                      quiet(Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _landingElite(view, theme),
                        ),
                      )),
                  ]),
              _notice(theme),
              // What the last event gave when it lands on a fork (a rival
              // outrun: the floor skipped), said above the doors.
              if (widget.run.lastEvent case final r?
                  when r.to == view.floor && r.passed)
                quiet(Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TowerEventResultLine(r, rolls: false),
                )),
              for (var i = 0; i < view.doors.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _card(view, i, t),
              ],
              const SizedBox(height: 16),
              quiet(InkButton(
                buttonKey: const Key('tower_door_take'),
                primary: true,
                label: tr(ref, 'tower_door_take'),
                onPressed: _held < 0 ? null : () => _take(_held),
              )),
            ],
          );
        },
      ),
    );
  }

  /// "An Elite foe waits on floor 8": the fight after the doors, whichever
  /// door is taken, bright on a soft dark ground over the bricks.
  Widget _landingElite(TowerDoorView view, ThemeData theme) => DecoratedBox(
        decoration: BoxDecoration(
            color: inkBlack.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(4)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
              tr(
                      ref,
                      view.landingElitePack
                          ? 'tower_door_landing_elite_pack'
                          : 'tower_door_landing_elite')
                  .replaceAll('{n}', '${view.floor}'),
              key: const Key('tower_door_landing_elite'),
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: Palette.warnRed, fontWeight: FontWeight.w600)),
        ),
      );

  Widget _card(TowerDoorView view, int i, double t) {
    final door = view.doors[i];
    // A Rest door says where it brings the hero's health (F2).
    String? fills;
    if (door.kind == TowerDoorKind.rest && (door.heal ?? 0) > 0) {
      final max = towerHealthOf(widget.run, widget.data).max;
      fills = tr(ref, 'tower_door_rest_fills')
          .replaceAll('{n}', '${towerRestFillOf(widget.run, widget.data)}')
          .replaceAll('{max}', '$max');
    }
    if (widget.bare && fills != null) {
      // The health now, then where the rest brings it (the manager: "Santé
      // 24/29" read as the health now).
      fills = '${widget.run.health} \u2192 '
          '${towerRestFillOf(widget.run, widget.data)}';
    }
    final card = _DoorCard(
      key: Key('tower_door_$i'),
      lean: widget.bare,
      door: door,
      fills: fills,
      lit: _held == i,
      onTap: () => _tapCard(i),
    );
    final keyed =
        KeyedSubtree(key: i < _cards.length ? _cards[i] : null, child: card);
    if (_taken < 0) return keyed;
    if (i != _taken) {
      return Opacity(opacity: (1 - t * 1.6).clamp(0.0, 1.0), child: keyed);
    }
    // The door taken: up to the header, a little larger, then into it.
    return Transform.translate(
      offset: Offset(0, -_lift * t),
      child: Transform.scale(
        scale: 1 + 0.03 * t,
        alignment: Alignment.topCenter,
        child: Opacity(
            opacity: (1 - ((t - 0.55) / 0.45)).clamp(0.0, 1.0), child: keyed),
      ),
    );
  }
}

/// A door card's worn-edge frame (Art's, 48 x 32 art pixels in nine slices,
/// 6 px corners, drawn at 2x): the plain one, and the Tower red for the held
/// door. The strip stands inside it.
class _DoorFrame extends StatelessWidget {
  const _DoorFrame(
      {required this.child,
      required this.lit,
      required this.onTap,
      this.gold = false});

  final Widget child;
  final bool lit;

  /// The held door's edge in gold, not the red frame (round 2).
  final bool gold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final frame = DecoratedBox(
      decoration: BoxDecoration(
        color: inkBlack,
        image: DecorationImage(
          image: AssetImage(lit && !gold
              ? 'assets/visuals/tower_ink/door_frame_lit_red.png'
              : 'assets/visuals/tower_ink/door_frame_normal.png'),
          // The corners hold the rivets (art pixels 5-6 and 41-42): cut at
          // art pixels 7 and 41 x 25, else a rivet cut through is stretched
          // into a grey dash along the card's foot. With scale 0.5 the slice
          // is read in the scaled picture's units, so each value is doubled.
          centerSlice: const Rect.fromLTRB(14, 14, 82, 50),
          scale: 0.5,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none,
        ),
      ),
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
    if (gold && lit) {
      return InkSeasonBehind(
          child: InkWell(
              onTap: onTap,
              child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                      border: Border.all(color: inkGold, width: 3)),
                  child: frame)));
    }
    return InkSeasonBehind(child: InkWell(onTap: onTap, child: frame));
  }
}

class _DoorCard extends ConsumerWidget {
  const _DoorCard(
      {super.key,
      required this.door,
      required this.lit,
      required this.onTap,
      this.fills,
      this.lean = false});

  /// The lean card (round 2): a shorter picture, no kind label, no flavour
  /// line; a Rest door says the health it brings as a heart, "15 → 24".
  final bool lean;

  final TowerDoorOption door;

  /// "Fills to 29 / 29", on a Rest door that heals.
  final String? fills;
  final bool lit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      NoWeather(child: _build(context, ref));

  Widget _build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return _DoorFrame(
      gold: lean,
      lit: lit,
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (lean)
          // The market's stall stands at the foot of its picture (the pots
          // and the lantern's base); the middle cut showed only the sky.
          TowerDoorStrip(door.kind,
              height: 46,
              alignment: door.kind == TowerDoorKind.market
                  ? Alignment.bottomCenter
                  : Alignment.center)
        else
          TowerDoorStrip(door.kind),
        SizedBox(height: lean ? 6 : 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!lean)
              Text(tr(ref, 'tower_door_kind_${door.kind.name}').toUpperCase(),
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: inkSand, letterSpacing: 1)),
            Text(towerDoorName(ref, door),
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontFamily: InkFonts.display, color: inkPaper)),
            if (!lean) const SizedBox(height: 2),
            if (!lean)
              Text(towerDoorLine(ref, door),
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            if (fills != null)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (lean) ...[
                    const Icon(Icons.favorite,
                        size: IconSize.s16, color: inkRed),
                    const SizedBox(width: 4),
                  ],
                  Text(fills!,
                      key: Key('tower_door_fills_${door.id}'),
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: inkPaper, fontWeight: FontWeight.w700)),
                ]),
              ),
            if (door.fallTo != null) ...[
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                    tr(ref, 'tower_door_fail')
                        .replaceAll('{n}', '${door.fallTo}'),
                    key: Key('tower_door_fail_${door.id}'),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: inkRed, fontWeight: FontWeight.w700)),
              ),
              Text(
                  tr(ref, 'tower_door_setback')
                      .replaceAll('{n}', '${door.setbacksLeft ?? 0}'),
                  key: Key('tower_door_setback_${door.id}'),
                  style: theme.textTheme.bodySmall?.copyWith(color: inkGrey)),
            ],
            if (towerDoorFigures(ref, door).isNotEmpty &&
                !(lean && fills != null))
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: towerDoorFigures(ref, door),
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: inkPaper, fontWeight: FontWeight.w700)),
                    // A door that is a roll shows the stat it is made with.
                    if (door.ability != null && door.chance != null) ...[
                      const TextSpan(text: '  '),
                      WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: InkAbilityMark(
                              key: Key('tower_door_ability_${door.id}'),
                              small: true,
                              label: tr(ref, abilityAbbrevKey(door.ability!)),
                              tip: tr(ref, 'stat_mark_tip').replaceAll(
                                  '{ability}',
                                  tr(ref, '${door.ability}_label')))),
                    ],
                  ]),
                  key: Key('tower_door_figures_${door.id}'),
                ),
              ),
          ],
        ),
      ]),
    );
  }
}
