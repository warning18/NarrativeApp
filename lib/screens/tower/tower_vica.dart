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
import '../../widgets/practice_overlay.dart';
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
  final pending = ref.read(towerDiscoveryProvider).pending;
  if (pending.isNotEmpty && pending.first == id) {
    ref.read(towerDiscoveryProvider.notifier).told(id);
  }
}

/// Vica and her bubble, over the whole floor (or the start page). [heroHint]:
/// the floor has the fire, where she shows the double-tap once, after the Gear
/// is known and when nothing newer waits.
class TowerVicaGuide extends ConsumerStatefulWidget {
  const TowerVicaGuide({super.key, this.heroHint = false});

  final bool heroHint;

  @override
  ConsumerState<TowerVicaGuide> createState() => _GuideState();
}

class _GuideState extends ConsumerState<TowerVicaGuide> {
  bool _heroDue = false;
  Rect? _rect;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted && !(p.getBool(towerInventoryHintKey) ?? false)) {
        setState(() => _heroDue = true);
      }
    }).catchError((_) {});
  }

  void _measure(String? target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Rect? rect;
      final me = context.findRenderObject();
      for (final at in _targets[target] ?? const <BuildContext>{}) {
        final box = at.mounted ? at.findRenderObject() : null;
        if (me is! RenderBox ||
            !me.hasSize ||
            box is! RenderBox ||
            !box.attached ||
            !box.hasSize) {
          continue;
        }
        final origin = me.globalToLocal(box.localToGlobal(Offset.zero));
        final r = (origin & box.size).intersect(Offset.zero & me.size);
        if (r.width >= 4 && r.height >= 4) {
          rect = r;
          break;
        }
      }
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
    final String id;
    final String textKey;
    final VoidCallback done;
    if (towerDiscoveryOn && d.pending.isNotEmpty) {
      id = d.pending.first;
      textKey = 'discover_$id';
      done = () => ref.read(towerDiscoveryProvider.notifier).told(id);
    } else if (widget.heroHint && _heroDue && d.shows('gear')) {
      id = 'hero';
      textKey = 'tower_inv_hint';
      done = _heroDone;
    } else {
      return const SizedBox.shrink();
    }
    final target = id == 'hero' ? 'hero' : _targetOf[id];
    _measure(target);
    final named = ref.watch(companionNameProvider);
    return LayoutBuilder(
      builder: (context, box) => PracticeHint(
        key: ValueKey('tower_vica_$id'),
        size: box.biggest,
        target: _rect,
        title: named.isNotEmpty ? named : tr(ref, 'practice_coach_name'),
        portrait:
            guidePortraitAsset(ref.watch(playerSessionProvider).alignmentLabel),
        text: tr(ref, textKey),
        counter: '',
        nextLabel: tr(ref, 'tower_vica_ok'),
        skipLabel: '',
        onNext: done,
        onSkip: done,
        stepKey:
            Key(id == 'hero' ? 'tower_inventory_hint' : 'tower_reveal_$id'),
        nextKey: const Key('tower_vica_ok'),
      ),
    );
  }
}
