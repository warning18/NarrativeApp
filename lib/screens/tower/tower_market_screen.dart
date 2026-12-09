// The Market, a screen of its own (v2.10.276, the user's layout A of 9
// December 2026): the store of a fixed shop's floor (10, 19, 20) or of a
// Market door is a room with three stalls in a row on the floor's plate, the
// hero walking in at the foot. A stall is tapped to open its goods in a
// sheet (the menu of goods, TowerStoreMenu, bought as ever); the smith's
// stall is under closed cloth before landing 21 and the third is scenery.
// What a stall holds and sells is Core's (tower_market.dart); this is the
// look. Off with [towerMarketScreenOn], as in most tests.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_coin_sink.dart'
    show towerSmithDiceOf, towerSmithFirstFloor;
import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_market.dart';
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_events.dart'
    show
        towerBloodHone,
        towerBuy,
        towerBuyExtraBoon,
        towerSmith,
        towerSmithableFaces;
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';
import 'tower_backdrop.dart';
import 'tower_floor_header.dart';
import 'tower_offer_view.dart' show towerDieName;
import 'tower_providers.dart';
import 'tower_store_menu.dart';

/// Whether a Market is its own screen (the app); the tests keep the store's
/// menu on the floor and turn this on to play the room.
bool towerMarketScreenOn = true;

const String _shops = 'assets/visuals/shops/';

/// A stall's picture, by its keeper.
String towerStallAsset(TowerStallKeeper keeper) => switch (keeper) {
      TowerStallKeeper.trader => '${_shops}last_lantern.png',
      TowerStallKeeper.smith => '${_shops}hammersmith_forge.png',
      TowerStallKeeper.stranger => '${_shops}black_market_docks.png',
      TowerStallKeeper.closed => '${_shops}blind_beggar_stall.png',
    };

/// The keeper standing by his stall (none for a closed one).
String? towerStallKeeperAsset(TowerStallKeeper keeper) => switch (keeper) {
      TowerStallKeeper.trader => 'assets/visuals/tower/npc/chandler.png',
      TowerStallKeeper.smith => 'assets/visuals/tower/npc/smith.png',
      TowerStallKeeper.stranger => null,
      TowerStallKeeper.closed => null,
    };

class TowerMarketScreen extends ConsumerStatefulWidget {
  const TowerMarketScreen({
    super.key,
    required this.run,
    required this.data,
    required this.market,
    required this.onLeave,
  });

  final TowerRun run;
  final TowerData data;
  final TowerMarketView market;

  /// Leaves the Market (the store closes and the floor's fight is next).
  final VoidCallback onLeave;

  @override
  ConsumerState<TowerMarketScreen> createState() => _TowerMarketScreenState();
}

class _TowerMarketScreenState extends ConsumerState<TowerMarketScreen>
    with SingleTickerProviderStateMixin {
  int? _open;
  late final AnimationController _walk = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _walk.value = 1;
    } else if (!_walk.isAnimating && _walk.value == 0) {
      _walk.forward();
    }
  }

  @override
  void dispose() {
    _walk.dispose();
    super.dispose();
  }

  TowerRun _now() => ref.read(towerProvider).value?.run ?? widget.run;

  /// The goods of stall [i] as a menu, bought against the run as it stands
  /// when a button is pressed (the sheet stays open between purchases).
  Widget _menu(WidgetRef ref, TowerRun run, int i) {
    final market = towerMarketOf(run, widget.data);
    if (market == null) return const SizedBox.shrink();
    final data = widget.data;
    final hero = towerHeroOf(run, data);
    final tower = ref.read(towerProvider.notifier);
    return TowerStoreMenu(
      goods: market.stalls[i].goods,
      wallet: run.coins,
      onBuy: (id) => tower.setRun(towerBuy(_now(), data, id)),
      onBuyExtra: () => tower.setRun(
          towerBuyExtraBoon(_now(), data, hero: towerHeroOf(_now(), data))),
      smithDice: [
        for (final (k, id) in towerSmithDiceOf(hero).indexed)
          (index: k, name: towerDieName(ref, id)),
      ],
      smithFaces: (die) => towerSmithableFaces(run, data, die, hero: hero),
      onSmith: (die, face) => tower.setRun(
          towerSmith(_now(), data, die, face, hero: towerHeroOf(_now(), data))),
      onBlood: (die, face) => tower.setRun(towerBloodHone(
          _now(), data, die, face,
          hero: towerHeroOf(_now(), data))),
    );
  }

  Future<void> _openStall(int i) async {
    setState(() => _open = i);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: inkBlack,
      isScrollControlled: true,
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      builder: (_) => Consumer(builder: (context, ref, _) {
        final run = ref.watch(towerProvider).value?.run ?? widget.run;
        return SafeArea(
          key: Key('tower_market_sheet_$i'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(_stallName(ref, widget.market.stalls[i].keeper),
                  style: const TextStyle(
                      fontFamily: InkFonts.display,
                      fontSize: 18,
                      color: inkPaper)),
              Flexible(child: SingleChildScrollView(child: _menu(ref, run, i))),
            ]),
          ),
        );
      }),
    );
    if (mounted) setState(() => _open = null);
  }

  String _stallName(WidgetRef ref, TowerStallKeeper k) => switch (k) {
        TowerStallKeeper.trader => tr(ref, 'tower_market_trader'),
        TowerStallKeeper.smith => tr(ref, 'tower_market_smith'),
        TowerStallKeeper.stranger => tr(ref, 'tower_market_stranger'),
        TowerStallKeeper.closed => tr(ref, 'tower_market_closed'),
      };

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    return Scaffold(
      key: const Key('tower_market'),
      appBar: AppBar(
        title: Text(tr(ref, 'tower_market_title')),
        actions: [
          IconButton(
            key: const Key('tower_market_leave_icon'),
            tooltip: tr(ref, 'tower_merchant_leave'),
            icon: const Icon(Icons.logout),
            onPressed: widget.onLeave,
          ),
        ],
      ),
      body: TowerBackdrop(
        floor: run.floor,
        asset: towerMarketPlate,
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: TowerFloorHeader(run: run, floor: run.floor)),
            ),
            Expanded(
              child: LayoutBuilder(builder: (context, box) {
                final w = box.maxWidth, h = box.maxHeight;
                final scale = w >= 576 ? 2.0 : 1.0;
                final slot = w / widget.market.stalls.length;
                final foot = h - 78;
                return Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    top: 6,
                    left: 0,
                    right: 0,
                    child: Center(
                        child: _Tag(tr(ref, 'tower_market_hint'),
                            key: const Key('tower_market_hint'))),
                  ),
                  for (final (i, s) in widget.market.stalls.indexed)
                    Positioned(
                      left: slot * i + (slot - 96 * scale) / 2,
                      top: foot - 64 * scale - 6,
                      child: _Stall(
                        key: Key('tower_stall_$i'),
                        stall: s,
                        scale: scale,
                        selected: _open == i,
                        name: _stallName(ref, s.keeper),
                        note: s.keeper == TowerStallKeeper.smith && !s.open
                            ? tr(ref, 'tower_market_smith_later')
                                .replaceAll('{n}', '$towerSmithFirstFloor')
                            : s.soldOut
                                ? tr(ref, 'tower_market_sold')
                                : null,
                        onTap: s.open ? () => _openStall(i) : null,
                      ),
                    ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 4,
                    child: AnimatedBuilder(
                      animation: _walk,
                      builder: (context, _) => _MarketHero(
                          key: const Key('tower_market_hero'),
                          raceId: run.raceId,
                          professionId: run.professionId,
                          t: _walk.value,
                          width: w),
                    ),
                  ),
                ]);
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  key: const Key('tower_market_leave'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: inkPaper,
                      backgroundColor: inkBlack,
                      side: const BorderSide(color: inkPaper)),
                  onPressed: widget.onLeave,
                  child: Text(tr(ref, 'tower_merchant_leave')),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {super.key, this.selected = false, this.dim = false});

  final String text;
  final bool selected;
  final bool dim;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: inkBlack,
            border: Border.all(color: selected ? inkRed : inkSlate)),
        child: Text(text,
            style: TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: 12,
                color: dim ? inkGrey : inkPaper)),
      );
}

/// One stall of the row: its picture with its keeper at the side, its name
/// under it; a tap opens it (a closed one does nothing).
class _Stall extends StatelessWidget {
  const _Stall({
    super.key,
    required this.stall,
    required this.scale,
    required this.selected,
    required this.name,
    required this.onTap,
    this.note,
  });

  final TowerStallView stall;
  final double scale;
  final bool selected;
  final String name;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final open = stall.open;
    Widget picture(String asset, double w, double h) {
      final image = Image.asset(asset,
          width: w,
          height: h,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, __, ___) => SizedBox(width: w, height: h));
      return open
          ? image
          : ColorFiltered(
              colorFilter: const ColorFilter.matrix(<double>[
                .45, 0, 0, 0, 0, //
                0, .45, 0, 0, 0, //
                0, 0, .45, 0, 0, //
                0, 0, 0, 1, 0,
              ]),
              child: image);
    }

    final keeper = open ? towerStallKeeperAsset(stall.keeper) : null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 96 * scale + 40 * scale,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            DecoratedBox(
              decoration: BoxDecoration(
                  border:
                      selected ? Border.all(color: inkRed, width: 2) : null),
              child: picture(
                  towerStallAsset(stall.keeper), 96 * scale, 64 * scale),
            ),
            if (keeper != null)
              Positioned(
                  left: 70 * scale,
                  bottom: -2,
                  child: Image.asset(keeper,
                      width: 64 * scale,
                      height: 64 * scale,
                      filterQuality: FilterQuality.none,
                      errorBuilder: (_, __, ___) =>
                          SizedBox(width: 64 * scale, height: 64 * scale))),
          ]),
          const SizedBox(height: 6),
          _Tag(name, selected: selected, dim: !open),
          if (note != null) ...[
            const SizedBox(height: 2),
            Text(note!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontFamily: InkFonts.prose, fontSize: 10, color: inkGrey)),
          ],
        ]),
      ),
    );
  }
}

/// The hero walking in from the left along the foot of the room (six walk
/// frames of 48 px, where the race and calling have a walk sheet; else the
/// first frame of the idle sheet, sliding), then standing. [t] runs 0 to 1.
class _MarketHero extends StatefulWidget {
  const _MarketHero({
    super.key,
    required this.raceId,
    required this.professionId,
    required this.t,
    required this.width,
  });

  final String raceId;
  final String professionId;
  final double t;
  final double width;

  @override
  State<_MarketHero> createState() => _MarketHeroState();
}

class _MarketHeroState extends State<_MarketHero> {
  static const int _walkFrames = 6;

  /// The races with a walk sheet (assets/visuals/heroes/anim): the humans
  /// have an idle sheet only.
  static const Set<String> _walkers = {'dwarf', 'elf', 'orc', 'voidkin'};

  String get _walk =>
      'assets/visuals/heroes/anim/${widget.raceId}_${widget.professionId}_walk_east.png';
  String get _idle =>
      'assets/visuals/heroes/anim/${widget.raceId}_${widget.professionId}_idle_east.png';

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final standing = t >= 1;
    final x =
        -48 + (widget.width * .24 - 24 + 48) * Curves.easeOut.transform(t);
    final walk = _walkers.contains(widget.raceId);
    final frame = standing || !walk ? 0 : (t * 14).floor() % _walkFrames;
    final sheet = walk && !standing ? _walk : (walk ? _walk : _idle);
    return SizedBox(
      height: 48,
      child: Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned(
          left: x,
          width: 48,
          height: 48,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: 0,
              maxWidth: 48.0 * 9,
              child: Transform.translate(
                offset: Offset(-48.0 * frame, 0),
                child: Image.asset(sheet,
                    height: 48,
                    fit: BoxFit.fitHeight,
                    filterQuality: FilterQuality.none,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
