// The notice when the oath grows (oaths v2, the user's yes of 29 December
// 2026, docs/ux-shots/oaths-v2/3_notices.png): after the guardian of floor
// 15 and of floor 25 (the Descent's depths 12 and 18), once, at the foot of
// the floor's page: the clan's banner, the three steps filled to the new
// one, "Your oath grows: {gain}", and at the first growth the clan's die now
// in the bag. The weather is never drawn over it (TowerSkyHole); the next tap
// anywhere puts it away.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_oath_terms.dart';
import '../../data/tower/tower_rewards.dart' show towerClanDieOf;
import '../../data/tower/tower_run.dart';
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart';
import '../../widgets/pixel_banner.dart';
import '../../widgets/tap_notice.dart' show onNextTap;
import 'ink/ink_palette.dart';
import 'tower_oath_card.dart';
import 'tower_sky_hole.dart';

/// Where the step last told of the current climb is kept: "seed:mode:step".
const String towerOathToldKey = 'tower_oath_told';

/// The oath's step [run] stands at, or 0 with no oath of the second version.
int towerOathStepNow(TowerRun run) {
  if (!run.oathTerms || towerOathOf(run.mainClanId) == null) return 0;
  return towerOathLevelAt(run.floor, descent: run.isDescent);
}

/// Whether [run]'s oath has grown since the step last told: the step to tell,
/// or null. The first look at a climb only notes its step (an oath sworn on
/// a later floor has not "grown").
Future<int?> towerOathGrownSince(TowerRun run) async {
  final step = towerOathStepNow(run);
  if (step == 0) return null;
  final prefs = await SharedPreferences.getInstance();
  final climb = '${run.seed}:${run.mode.name}';
  final told = prefs.getString(towerOathToldKey);
  await prefs.setString(towerOathToldKey, '$climb:$step');
  if (told == null || !told.startsWith('$climb:')) return null;
  final before = int.tryParse(told.substring(climb.length + 1)) ?? step;
  return step > before ? step : null;
}

/// The notice itself, at the foot of the floor's page.
class TowerOathGrowsNotice extends ConsumerStatefulWidget {
  const TowerOathGrowsNotice({
    super.key,
    required this.run,
    required this.data,
    required this.step,
    required this.onDone,
  });

  final TowerRun run;
  final TowerData data;
  final int step;
  final VoidCallback onDone;

  @override
  ConsumerState<TowerOathGrowsNotice> createState() =>
      _TowerOathGrowsNoticeState();
}

class _TowerOathGrowsNoticeState extends ConsumerState<TowerOathGrowsNotice> {
  VoidCallback? _cancel;

  @override
  void initState() {
    super.initState();
    // The next tap anywhere puts it away (that tap goes on), as the app's
    // other notices.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cancel = onNextTap(widget.onDone);
    });
  }

  @override
  void dispose() {
    _cancel?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final clan = run.mainClanId;
    final oath = towerOathOf(clan)!;
    final colour = towerOathColour(ref, clan);
    var gain = towerOathGainText(ref, oath, widget.step).trim();
    if (gain.endsWith('.')) gain = gain.substring(0, gain.length - 1);
    // The clan's die arrives with the first growth (Core's rule): said once,
    // when it is in the bag.
    final die = towerClanDieOf(clan, widget.data.dice);
    final dieIn = widget.step == 2 &&
        die != null &&
        towerHeroOf(run, widget.data).ownedDice.containsKey(die);
    final banner = clanBannerId(clan);
    final costMoved = widget.step > 1 &&
        towerOathTermsAt(oath, widget.step).view().costFigure !=
            towerOathTermsAt(oath, widget.step - 1).view().costFigure;
    return TowerSkyHole(
      child: Container(
        key: const Key('tower_oath_grows_notice'),
        padding: const EdgeInsets.fromLTRB(10, 10, 12, 12),
        decoration: BoxDecoration(
          color: inkDeep,
          border: Border.all(color: inkSlate, width: 2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (banner != null)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SizedBox(
                width: 22,
                height: 44,
                child: FittedBox(
                    child: SizedBox(
                        width: pixelBannerSize.width,
                        height: pixelBannerSize.height,
                        child: PixelBanner(id: banner, scale: 1))),
              ),
            ),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(children: [
                    for (var s = 1; s <= 3; s++)
                      Container(
                        width: 18,
                        height: 12,
                        margin: const EdgeInsets.only(right: 4, bottom: 4),
                        decoration: BoxDecoration(
                            color:
                                s <= widget.step ? colour : Colors.transparent,
                            border: Border.all(color: inkPaper, width: 1.5)),
                      ),
                  ]),
                  Text(tr(ref, 'tower_oath_grows').replaceAll('{gain}', gain),
                      key: const Key('tower_oath_grows_line'),
                      style: inkProse(14, inkPaper,
                          height: 1.25, weight: FontWeight.w700)),
                  // A cost that moves with the step (the Vigil's) is told
                  // too, in the card's words.
                  if (costMoved) ...[
                    const SizedBox(height: 4),
                    Text.rich(
                        TextSpan(children: [
                          TextSpan(
                              text:
                                  '${tr(ref, 'tower_bargain_cost').toUpperCase()}\u2002',
                              style: inkDisplay(12, inkSand, height: 1.25)),
                          TextSpan(
                              text: towerOathCostText(ref, oath, widget.step)),
                        ]),
                        key: const Key('tower_oath_cost_line'),
                        style: inkProse(13, inkPaper, height: 1.25)),
                  ],
                  if (dieIn) ...[
                    const SizedBox(height: 4),
                    Text(tr(ref, 'tower_oath_die_yours'),
                        key: const Key('tower_oath_die_line'),
                        style: inkProse(13, inkPaper.withValues(alpha: .85),
                            height: 1.25)),
                  ],
                ]),
          ),
        ]),
      ),
    );
  }
}
