// Vica presents the Tower's firsts (2.10.415, the user's request): in place
// of the small "New: …" boxes she says what has just arrived (a tab, the
// purse, the weather's tag, the cards, the hero by the fire) in ONE short
// line in an iron frame (tower_vica_line.dart, the user's yes of 26
// December): a thin gold ring round what it names, the page not dimmed, a tap
// anywhere reads it away and does nothing else. One line at a time, each line
// once (the discovery's `pending`, kept by tower_discovery_v1). The lines of
// the fight (odds, kept, the face tip, the foe's "?") are gone with the framed
// fight page they pointed at: the simple page says them in its own words.
//
// Looks only: what arrives and when is the discovery's (tower_discovery.dart)
// and Core's locks.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_strings.dart';
import '../../providers/player_session_provider.dart';
import '../../providers/tutorial_provider.dart' show towerLessonsProvider;
import '../../tutorial/guide_tour.dart' show guidePortraitAsset;
import 'tower_vica_line.dart';
import 'tower_discovery.dart';
import 'tower_inventory.dart'
    show towerInventoryHintKey, towerInventoryHintSpent;

/// What each line presents: the tab of the first reward, the purse, the
/// weather's tag, the Marks button, the hero by the fire.
const Map<String, String> _targetOf = {
  // The tabs' lines point at the way into the hero's panel (2.10.555: no
  // tab banners): the portrait, or the hero himself by the fire.
  'stats': 'portrait',
  'gear': 'portrait',
  'dice': 'portrait',
  'spells': 'portrait',
  'gold': 'gold',
  'cards': 'cards',
  'weather': 'weather',
  'marks': 'marks',
  'oaths': 'climb',
  'descent': 'descent',
  'heat': 'heat',
  'flag': 'flag',
  // The setback told on the flag (2.10.523): said beside it, once.
  'setback': 'flag',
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

/// What the floor page says above the scene by the fire (its health and
/// foes, then its red tags): Vica's tip on the hero never lies on them
/// (2.10.541). Two marks, as either can be missing.
const String towerVicaKeepId = 'keep';
const String towerVicaKeepTagsId = 'keep_tags';

/// The words over the foe's flag (Fight and the foes' names).
const String towerVicaFlagWordsId = 'flag_words';

/// The room a tip takes at the text's normal size (two lines and the frame).
const double towerVicaLineRoom = 84;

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
  'cards',
};
const Set<String> towerVicaStartIds = {'marks', 'oaths', 'descent'};
const Set<String> towerVicaHeatIds = {'heat'};

/// Whether something presenting [target] is on the screen.
/// Where [id]'s line points: its target; a tab's line, at the portrait, or
/// by the fire (no portrait) at the hero.
String? _targetFor(String id) {
  final t = _targetOf[id];
  if (t == 'portrait' && !_present('portrait')) return 'hero';
  return t;
}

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

/// Where every [target] in sight sits within [me] (the die buttons, one
/// mark each).
List<Rect> _rectsIn(RenderObject? me, String target) {
  if (me is! RenderBox || !me.hasSize) return const [];
  return [
    for (final at in _targets[target] ?? const <BuildContext>{})
      if (at.mounted ? at.findRenderObject() : null case final RenderBox box
          when box.attached && box.hasSize)
        me.globalToLocal(box.localToGlobal(Offset.zero)) & box.size,
  ];
}

/// The first line of [ids] still to be said.
String? _nextOf(TowerDiscoveryState d, Set<String> ids,
    {bool needsTarget = false}) {
  if (!towerDiscoveryOn) return null;
  for (final id in d.pending) {
    if (!ids.contains(id)) continue;
    if (needsTarget && !_present(_targetFor(id))) continue;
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
  const TowerVicaGuide(
      {super.key,
      this.ids = towerVicaFloorIds,
      this.heroHint = false,
      this.bag = false,
      this.fills = const {},
      this.floorKey});

  /// Words set in a line's text ('{stat}' of the setback's).
  final Map<String, String> fills;

  final Set<String> ids;
  final bool heroHint;

  /// By the fire (2.10.555): her line on what the hero carries points at
  /// the hero, and says to double-tap him.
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
    SharedPreferences.getInstance().then((p) {
      if (mounted && !(p.getBool(towerInventoryHintKey) ?? false)) {
        setState(() => _heroDue = true);
      }
    }).catchError((_) {});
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
    // The tutorial skipped or off: not a word (what arrives still opens).
    if (!ref.watch(towerLessonsProvider)) return const SizedBox.shrink();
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
    _measure(id == 'hero' ? 'hero' : _targetFor(id));
    // Where the line sits: on the offer page (the cards' target is in sight)
    // in the column right of the ladder, between the last button and the foot;
    // elsewhere under the bar, so it never lies on the floor's main button,
    // the hero or the fire.
    final onOffer = _present('cards');
    // The tip on the hero sits low, just over the hero and the floor's main
    // buttons,
    // when the scene leaves it room under what the page says (by the fire:
    // its health and red tags); else under the bar.
    double? low;
    final me = context.findRenderObject();
    if (id == 'hero' && !onOffer && me is RenderBox && me.hasSize) {
      final keep = [
        for (final k in const [towerVicaKeepId, towerVicaKeepTagsId])
          ..._rectsIn(me, k).map((r) => r.bottom),
      ];
      final hero = _rectIn(me, 'hero');
      if (keep.isNotEmpty && hero != null) {
        // The floor's main buttons: Fight, and by the fire the foe's flag.
        final floor = [
          hero.top,
          for (final t in const ['fight', 'flag', towerVicaFlagWordsId])
            if (_rectIn(me, t) case final r?) r.top,
        ].reduce(math.min);
        final room = MediaQuery.textScalerOf(context).scale(towerVicaLineRoom);
        if (floor - keep.reduce(math.max) >= room + 12) {
          low = me.size.height - floor + 6;
        }
      }
    }
    return TowerVicaLine(
      key: Key(id == 'hero' ? 'tower_inventory_hint' : 'tower_reveal_$id'),
      text: widget.fills.entries.fold(
          tr(ref,
              id == 'hero' && widget.bag ? 'tower_bag_hint' : _textKeyOf(id)),
          (t, f) => t.replaceAll(f.key, f.value)),
      portrait:
          guidePortraitAsset(ref.watch(playerSessionProvider).alignmentLabel),
      ring: _rect,
      // The flag and Fight are main buttons: a tap on it is never swallowed.
      through: [
        for (final t in const ['flag', 'fight'])
          if (_rectIn(context.findRenderObject(), t) case final f?) f,
      ],
      top: onOffer || low != null ? null : 120,
      bottom: onOffer ? 24 : low,
      left: onOffer ? 58 : 12,
      onClose: done,
    );
  }
}
