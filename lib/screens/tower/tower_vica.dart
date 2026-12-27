// Vica presents the Tower's firsts (2.10.415, the user's request): in place
// of the small "New: …" boxes, she walks to what has just arrived (a tab, the
// purse, the weather's tag, the hero by the fire) and says it in the practice
// fight's bubble (widgets/practice_overlay.dart). One bubble at a time, each
// line once (the discovery's `pending`, kept by tower_discovery_v1), "Got it"
// sends her away; the dim and the dog take no touch, so what she presents
// stays tappable, and a tap on it counts as read. Reduced motion: she sits
// there at once, as in the practice fight.
//
// Looks only: what arrives and when is the discovery's (tower_discovery.dart)
// and Core's locks.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_strings.dart';
import '../../providers/companion_name_provider.dart';
import '../../providers/player_session_provider.dart';
import '../../tutorial/guide_tour.dart' show guidePortraitAsset;
import '../../theme/palette.dart';
import '../../widgets/practice_overlay.dart';
import '../../widgets/vica_dog.dart';
import 'tower_discovery.dart';
import 'tower_inventory.dart'
    show towerInventoryHintKey, towerInventoryHintSpent;

/// What each line presents: the tab of the first reward, the purse, the
/// weather's tag, the Marks button, the hero by the fire.
const Map<String, String> _targetOf = {
  'stats': 'tab_stats',
  'gear': 'tab_gear',
  'dice': 'tab_dice',
  'spells': 'tab_spells',
  'gold': 'gold',
  'weather': 'weather',
  'marks': 'marks',
  'oaths': 'climb',
  'descent': 'descent',
  'heat': 'heat',
  'odds': 'odds',
  'kept': 'kept',
  'facetip': 'facetip',
  'flag': 'flag',
  // The setback told on the flag (2.10.523): said beside it, once.
  'setback': 'flag',
  'foedie': 'foedie',
};

/// The elements on the screen now, by what they present (the purse can show
/// twice: the header's and the floor's; the first one in sight is lit).
final Map<String, Set<BuildContext>> _targets = {};

/// Marks [child] as the thing Vica points at for [id].
class TowerVicaTarget extends StatefulWidget {
  const TowerVicaTarget({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  State<TowerVicaTarget> createState() => _TargetState();
}

class _TargetState extends State<TowerVicaTarget> {
  String? _id;

  @override
  Widget build(BuildContext context) {
    if (_id != widget.id) {
      _targets[_id]?.remove(context);
      _id = widget.id;
      (_targets[widget.id] ??= {}).add(context);
    }
    return widget.child;
  }

  @override
  void dispose() {
    _targets[_id]?.remove(context);
    super.dispose();
  }
}

/// The player touched what [id] presents: its line counts as read.
void towerVicaTouched(WidgetRef ref, String id) {
  if (ref.read(towerDiscoveryProvider).pending.contains(id)) {
    ref.read(towerDiscoveryProvider.notifier).told(id);
  }
}

/// The lines each place says (a line waits for its place: the odds' is said
/// in the fight, not on the floor that reached it).
const Set<String> towerVicaFloorIds = {
  'flag',
  'setback',
  'stats',
  'gear',
  'dice',
  'spells',
  'gold',
  'weather',
};
const Set<String> towerVicaStartIds = {'marks', 'oaths', 'descent'};
const Set<String> towerVicaHeatIds = {'heat'};
const Set<String> towerVicaFightIds = {'odds', 'kept', 'facetip', 'foedie'};

/// Lines that wait for a gesture, not OK: the flag's goes when the flag is
/// tapped (2.10.445).
const Set<String> _gestureIds = {'flag'};

/// Whether something presenting [target] is on the screen.
bool _present(String? target) =>
    (_targets[target] ?? const <BuildContext>{}).any((c) => c.mounted);

/// Where the first [target] in sight sits within [me], cut to it.
Rect? _rectIn(RenderObject? me, String? target) {
  if (me is! RenderBox || !me.hasSize) return null;
  for (final at in _targets[target] ?? const <BuildContext>{}) {
    final box = at.mounted ? at.findRenderObject() : null;
    if (box is! RenderBox || !box.attached || !box.hasSize) continue;
    final origin = me.globalToLocal(box.localToGlobal(Offset.zero));
    final r = (origin & box.size).intersect(Offset.zero & me.size);
    if (r.width >= 4 && r.height >= 4) return r;
  }
  return null;
}

/// The first line of [ids] still to be said.
String? _nextOf(
  TowerDiscoveryState d,
  Set<String> ids, {
  bool needsTarget = false,
}) {
  if (!towerDiscoveryOn) return null;
  for (final id in d.pending) {
    if (!ids.contains(id)) continue;
    if (needsTarget && !_present(_targetOf[id])) continue;
    return id;
  }
  return null;
}

/// The words of [id]'s line.
String _textKeyOf(String id) =>
    id == 'hero' ? 'tower_inv_hint' : 'discover_$id';

/// The floor ('seed:floor') on which Vica has said her line, if any: one a
/// floor at most ([TowerVicaGuide.floorKey]).
String? towerVicaToldOn;

/// The line in her bubble, and the floor it is said on: kept outside the
/// guide, which leaves the tree while a tab is open (a tap on the tab reads
/// the line away).
String? _shown;
String? _shownOn;

/// A new visit to the floors: she may speak again where she stands.
void towerVicaNewVisit() => towerVicaToldOn = _shown = _shownOn = null;

/// Vica and her bubble, over the whole floor (or the start page, or the Heat
/// step): the first line of [ids] still to be said. [heroHint]: the floor has
/// the fire, where she shows the double-tap once, after the Gear is known and
/// when nothing newer waits.
class TowerVicaGuide extends ConsumerStatefulWidget {
  const TowerVicaGuide({
    super.key,
    this.ids = towerVicaFloorIds,
    this.heroHint = false,
    this.bag = false,
    this.fills = const {},
    this.floorKey,
  });

  /// Words set in a line's text ('{stat}' of the setback's).
  final Map<String, String> fills;

  final Set<String> ids;
  final bool heroHint;

  /// The fire's tabs fold behind a bag (fire B): her line on what the hero
  /// carries points at the bag, and says to tap it.
  final bool bag;

  /// The floor she speaks on ('seed:floor'), or null (the start page, the
  /// Heat step). On a floor she says one line at most (#1863, QA's finding
  /// 8): once it is read, the next waits for the next floor.
  final String? floorKey;

  @override
  ConsumerState<TowerVicaGuide> createState() => _GuideState();
}

class _GuideState extends ConsumerState<TowerVicaGuide> {
  bool _heroDue = false;

  Rect? _rect;

  @override
  void initState() {
    super.initState();
    if (!widget.heroHint) return;
    SharedPreferences.getInstance()
        .then((p) {
          if (mounted && !(p.getBool(towerInventoryHintKey) ?? false)) {
            setState(() => _heroDue = true);
          }
        })
        .catchError((_) {});
  }

  void _measure(String? target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final rect = _rectIn(context.findRenderObject(), target);
      if (rect != _rect) setState(() => _rect = rect);
    });
  }

  void _heroDone() {
    towerInventoryHintSpent();
    setState(() => _heroDue = false);
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(towerDiscoveryProvider);
    final floorKey = widget.floorKey;
    // A line read by a touch on what it presents (the flag's) counts too.
    if (_shown case final shown? when !d.pending.contains(shown)) {
      if (_shownOn != null) towerVicaToldOn = _shownOn;
      _shown = _shownOn = null;
    }
    if (floorKey != null && towerVicaToldOn == floorKey) {
      return const SizedBox.shrink();
    }
    final String id;
    final VoidCallback told;
    // A line waits for what it presents (the weather's for a floor with
    // weather, the Descent's for its card).
    if (_nextOf(d, widget.ids, needsTarget: true) case final next?) {
      id = next;
      told = () => ref.read(towerDiscoveryProvider.notifier).told(id);
    } else if (widget.heroHint && _heroDue && d.shows('gear')) {
      id = 'hero';
      told = _heroDone;
    } else {
      return const SizedBox.shrink();
    }
    void done() {
      if (floorKey != null) towerVicaToldOn = floorKey;
      _shown = _shownOn = null;
      told();
    }

    if (id != 'hero') {
      _shown = id;
      _shownOn = floorKey;
    }
    _measure(id == 'hero' ? (widget.bag ? 'bag' : 'hero') : _targetOf[id]);
    final named = ref.watch(companionNameProvider);
    return LayoutBuilder(
      builder: (context, box) => PracticeHint(
        key: ValueKey('tower_vica_$id'),
        size: box.biggest,
        target: _rect,
        title: named.isNotEmpty ? named : tr(ref, 'practice_coach_name'),
        portrait: guidePortraitAsset(
          ref.watch(playerSessionProvider).alignmentLabel,
        ),
        text: widget.fills.entries.fold(
          tr(
            ref,
            id == 'hero' && widget.bag ? 'tower_bag_hint' : _textKeyOf(id),
          ),
          (t, f) => t.replaceAll(f.key, f.value),
        ),
        counter: '',
        nextLabel: _gestureIds.contains(id) ? '' : tr(ref, 'tower_vica_ok'),
        skipLabel: '',
        onNext: done,
        onSkip: done,
        stepKey: Key(
          id == 'hero' ? 'tower_inventory_hint' : 'tower_reveal_$id',
        ),
        nextKey: const Key('tower_vica_ok'),
      ),
    );
  }
}

/// Vica in a Tower fight (2.10.416): docked at the top of the screen, over
/// the title bar, sitting beside her bubble, so she never covers the dice,
/// the foes' intents or Confirm; no dim. Only while the fight is [calm] (no
/// dice in the air, no foe's turn playing), and only for what is on the
/// screen: a gold frame marks it.
class TowerVicaDock extends ConsumerStatefulWidget {
  const TowerVicaDock({super.key, required this.calm, this.tipUp = false});

  final bool calm;

  /// The face tip is showing: only its own line may come, the others wait
  /// for it to leave (two bubbles never at once).
  final bool tipUp;

  @override
  ConsumerState<TowerVicaDock> createState() => _DockState();
}

class _DockState extends ConsumerState<TowerVicaDock> {
  final OverlayPortalController _portal = OverlayPortalController();
  Rect? _rect;
  String? _id;

  @override
  void initState() {
    super.initState();
    _portal.show();
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(towerDiscoveryProvider);
    final id = widget.calm
        ? _nextOf(
            d,
            widget.tipUp ? const {'facetip'} : towerVicaFightIds,
            needsTarget: true,
          )
        : null;
    if (id != _id || id != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final overlay = Overlay.maybeOf(context);
        final rect = id == null
            ? null
            : _rectIn(overlay?.context.findRenderObject(), _targetOf[id]);
        // No line for what is not on the screen.
        final shown = rect == null ? null : id;
        if (rect != _rect || shown != _id) {
          setState(() {
            _rect = rect;
            _id = shown;
          });
        }
      });
    }
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) {
        final id = _id;
        final rect = _rect;
        if (id == null || rect == null || !widget.calm) {
          return const SizedBox.shrink();
        }
        return _Dock(
          id: id,
          target: rect,
          onDone: () => ref.read(towerDiscoveryProvider.notifier).told(id),
        );
      },
      child: const SizedBox.shrink(),
    );
  }
}

class _Dock extends ConsumerWidget {
  const _Dock({required this.id, required this.target, required this.onDone});

  final String id;
  final Rect target;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final named = ref.watch(companionNameProvider);
    final pad = MediaQuery.paddingOf(context);
    const dog = vicaDogSize * 0.86;
    final alignment = vicaAlignmentOfSit(
      guidePortraitAsset(ref.watch(playerSessionProvider).alignmentLabel),
    );
    return Stack(
      children: [
        Positioned.fromRect(
          rect: target.inflate(4),
          child: IgnorePointer(
            child: DecoratedBox(
              key: const Key('tower_vica_light'),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Palette.goldDark, width: 3),
              ),
            ),
          ),
        ),
        Positioned(
          top: pad.top + 4,
          left: 6,
          // Clear of the feedback button, top right of every screen.
          right: 50,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IgnorePointer(
                child: SizedBox(
                  width: dog,
                  height: dog,
                  child: FittedBox(
                    child: VicaDog(
                      alignment: alignment,
                      walking: false,
                      delta: Offset.zero,
                      gait: 0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Material(
                  key: Key('tower_reveal_$id'),
                  color: Palette.practiceParchment,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(
                      color: Palette.practiceEdge,
                      width: 2.5,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 8, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          named.isNotEmpty
                              ? named
                              : tr(ref, 'practice_coach_name'),
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Palette.practiceEdge,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tr(ref, _textKeyOf(id)),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Palette.practiceInk,
                                height: 1.2,
                              ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton(
                            key: const Key('tower_vica_ok'),
                            onPressed: onDone,
                            style: FilledButton.styleFrom(
                              backgroundColor: Palette.practiceGreen,
                              foregroundColor: Palette.apolloCream,
                              visualDensity: VisualDensity.compact,
                              minimumSize: const Size(56, 32),
                            ),
                            child: Text(tr(ref, 'tower_vica_ok')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
