// The Market, a screen of its own (v2.10.276, the user's layout A of 9
// December 2026): the store of a fixed shop's floor (10, 19, 20) or of a
// Market door is a room with three stalls in a row on the floor's plate, the
// hero walking in at the foot. A stall is tapped to open its goods in a
// sheet (the menu of goods, TowerStoreMenu, bought as ever); the smith's
// stall is under closed cloth before landing 21 and the third is scenery.
// What a stall holds and sells is Core's (tower_market.dart); this is the
// look. Off with [towerMarketScreenOn], as in most tests.
import 'descent_words.dart';

import 'package:flutter/material.dart';

import '../../widgets/pixel_ui.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_floor9_stall.dart' show towerFloor9Stall;
import '../../data/tower/tower_coin_sink.dart' show towerSmithDiceOf;
import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_market.dart';
import '../../data/tower/tower_tables.dart' show TowerTableKind;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_events.dart'
    show
        towerBloodHone,
        towerBuyExtraBoon,
        towerSmith,
        towerSmithSkillsOf,
        towerSmithableFaces;
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';
import 'tower_backdrop.dart';
import 'tower_bonfire.dart';
import 'tower_coin_view.dart' show TowerCoinChip;
import 'tower_merchant_keeper.dart';
import 'tower_floor_header.dart';
import 'tower_offer_view.dart' show TowerOfferView, towerDieName;
import 'tower_providers.dart';
import 'tower_stall_gear.dart';
import 'tower_store_menu.dart';

/// Whether a Market is its own screen (the app); the tests keep the store's
/// menu on the floor and turn this on to play the room.
bool towerMarketScreenOn = true;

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
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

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
      onBuy: (id) => towerBuyAsking(context, this.ref, _now(), data, id),
      onBuyExtra: () => tower.setRun(
        towerBuyExtraBoon(_now(), data, hero: towerHeroOf(_now(), data)),
      ),
      smithDice: [
        for (final (k, id) in towerSmithDiceOf(hero).indexed)
          (index: k, name: towerDieName(ref, id)),
      ],
      smithFaces: (die) => towerSmithableFaces(run, data, die, hero: hero),
      smithSkills: (die) => towerSmithSkillsOf(run, data, die, hero: hero),
      onSmith: (die, face) => tower.setRun(
        towerSmith(_now(), data, die, face, hero: towerHeroOf(_now(), data)),
      ),
      onBlood: (die, face) => tower.setRun(
        towerBloodHone(
          _now(),
          data,
          die,
          face,
          hero: towerHeroOf(_now(), data),
        ),
      ),
    );
  }

  /// The merchant's shop as a pop-in over the stage (the user, 10 December:
  /// "like in rpg games", then "wood planks and looking like a merchant
  /// stall"): an awning, a plank sign with his name, his portrait and greeting,
  /// the coins in hand, his goods as rows, and a plank counter to leave by.
  Future<void> _openStall(int i) async {
    setState(() => _open = i);
    final keeper = widget.market.stalls[i].keeper;
    // The goods rows wear the Tower's panels: the dialog's route carries the
    // screen's themes over, as showDialog does.
    final themes = InheritedTheme.capture(
      from: context,
      to: Navigator.of(context, rootNavigator: true).context,
    );
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'close',
      barrierColor: inkBlack.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (dialogContext, _, __) => themes.wrap(
        Consumer(
          builder: (context, ref, _) {
            final run = ref.watch(towerProvider).value?.run ?? widget.run;
            return SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 420,
                      maxHeight: MediaQuery.sizeOf(context).height * 0.82,
                    ),
                    child: Material(
                      key: Key('tower_market_sheet_$i'),
                      color: Colors.transparent,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Art's wood (v2.10.299): a striped awning, a parchment sign
                          // with the keeper's name, plank posts and a plank counter.
                          const PixelTile(
                            asset: _shopAwning,
                            scale: 2,
                            fallback: _awning,
                            child: SizedBox(height: 44, width: double.infinity),
                          ),
                          Transform.translate(
                            offset: const Offset(0, -6),
                            child: PixelNine(
                              asset: _shopSign,
                              slice: 8,
                              scale: 2,
                              fallback: _signWood,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 30,
                                vertical: 12,
                              ),
                              child: Text(
                                _stallName(ref, keeper),
                                key: const Key('tower_market_sign'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: InkFonts.display,
                                  fontSize: 20,
                                  color: _woodSignInk,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const PixelTile(
                                    asset: _shopPost,
                                    axis: Axis.vertical,
                                    fallback: _postWood,
                                    child: SizedBox(width: 28),
                                  ),
                                  Expanded(
                                    child: Container(
                                      color: _woodDark,
                                      padding: const EdgeInsets.fromLTRB(
                                        10,
                                        10,
                                        10,
                                        6,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                key: const Key(
                                                  'tower_market_portrait',
                                                ),
                                                width: 76,
                                                height: 76,
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFF1A1C26,
                                                  ),
                                                  border: Border.all(
                                                    color: _woodLight,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: Image.asset(
                                                  _portrait(keeper),
                                                  fit: BoxFit.contain,
                                                  filterQuality:
                                                      FilterQuality.none,
                                                  errorBuilder: (_, __, ___) =>
                                                      const SizedBox.shrink(),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      _greeting(ref, keeper),
                                                      key: const Key(
                                                        'tower_market_greeting',
                                                      ),
                                                      style: const TextStyle(
                                                        fontFamily:
                                                            InkFonts.prose,
                                                        fontStyle:
                                                            FontStyle.italic,
                                                        fontSize: 13,
                                                        color: _woodCream,
                                                      ),
                                                    ),
                                                    TowerCoinChip(
                                                      coins: run.coins,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Flexible(
                                            child: SingleChildScrollView(
                                              child: _menu(ref, run, i),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const PixelTile(
                                    asset: _shopPost,
                                    axis: Axis.vertical,
                                    fallback: _postWood,
                                    child: SizedBox(width: 28),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            color: _woodDark,
                            padding: const EdgeInsets.fromLTRB(40, 4, 40, 8),
                            child: OutlinedButton(
                              key: const Key('tower_market_close'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _woodCream,
                                backgroundColor: _woodDark,
                                side: const BorderSide(color: _woodCream),
                              ),
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(),
                              child: Text(tr(ref, 'tower_market_close')),
                            ),
                          ),
                          // The plank counter, a cap at each end.
                          const Row(
                            children: [
                              _ShopCap(),
                              Expanded(
                                child: PixelTile(
                                  asset: _shopCounter,
                                  fallback: _counterWood,
                                  child: SizedBox(height: 28),
                                ),
                              ),
                              _ShopCap(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    if (mounted) setState(() => _open = null);
  }

  String _portrait(TowerStallKeeper k) => k == TowerStallKeeper.smith
      ? 'assets/visuals/tower/npc/smith.png'
      : 'assets/visuals/tower/npc/chandler.png';

  String _greeting(WidgetRef ref, TowerStallKeeper k) => switch (k) {
        TowerStallKeeper.smith => tr(ref, 'tower_market_greet_smith'),
        // Floor 9's (tower_floor9_stall.dart): who waits on the next floor.
        _ when widget.market.floor == towerFloor9Stall => tr(
            ref,
            'tower_market_greet_floor9',
          ),
        _ => tr(ref, 'tower_market_greet_trader'),
      };

  String _stallName(WidgetRef ref, TowerStallKeeper k) => switch (k) {
        TowerStallKeeper.trader => tr(ref, 'tower_market_trader'),
        TowerStallKeeper.smith => tr(ref, 'tower_market_smith'),
        TowerStallKeeper.stranger => tr(ref, 'tower_market_stranger'),
        TowerStallKeeper.closed => tr(ref, 'tower_market_closed'),
      };

  /// The three cards of a boon bought here: the same table as a floor's stall
  /// (tower_stall_boon_table). A card taken goes to the hero and the Market
  /// comes back (a second boon deals its own three); Not now leaves, as on the
  /// floor (the rule for what leaving takes is Core's).
  Widget _boonTable(TowerRun run) => PopScope(
        // The Back arrow does not leave with a card taken for you: the boon
        // is paid for, so it says to choose one (the run keeps the table).
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                key: const Key('tower_boon_choose_first'),
                content: Text(tr(ref, 'tower_boon_choose')),
              ),
            );
        },
        child: Scaffold(
          key: const Key('tower_market_boon'),
          appBar: AppBar(
            title: Text(tr(ref, 'tower_market_title')),
            automaticallyImplyLeading: false,
          ),
          body: TowerBackdrop(
            floor: run.floor,
            child: SafeArea(
              // The table's list pads 8 left and 16 right (the tabs' side) and
              // the fan leans left: 20 more on the left centres it, and keeps
              // the left card's edge off the screen's (checked at 360).
              child: Padding(
                padding: const EdgeInsets.only(left: 20),
                child: TowerOfferView(
                  key: const Key('tower_stall_boon_table'),
                  run: run.copyWith(
                    offer: run.stallOffer,
                    table: TowerTableKind.loot,
                  ),
                  data: widget.data,
                  boon: true,
                  // No way out but a card: the boon is paid for.
                  onPick: (i) => i == null
                      ? null
                      : ref.read(towerProvider.notifier).takeStallBoon(i),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    // A boon bought at the trader: its three cards come to the table here, as
    // on a floor's own stall (#1741); the shop pop-in closes to show them.
    ref.listen(towerProvider, (prev, next) {
      final had = prev?.value?.run?.stallOffer.isNotEmpty ?? false;
      final has = next.value?.run?.stallOffer.isNotEmpty ?? false;
      if (!had && has && _open != null) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
    });
    final live = ref.watch(towerProvider).value?.run ?? widget.run;
    if (live.stallOffer.isNotEmpty) return _boonTable(live);
    final run = widget.run;
    // The merchants who sell here sit in front of the fire; a closed stall is
    // not drawn (the user, 9 December: the Market is the bonfire stage with its
    // merchants beside the hero).
    final sellers = [
      for (final (i, s) in widget.market.stalls.indexed)
        if (s.open) i,
    ];
    final band = towerGroundKeyOf(run.floor);
    return Scaffold(
      key: const Key('tower_market'),
      appBar: AppBar(
        title: Text(tr(ref, 'tower_market_title')),
        actions: [
          IconButton(
            key: const Key('tower_market_leave_icon'),
            tooltip: tr(
              ref,
              towerKeyFor('tower_merchant_leave', descent: run.isDescent),
            ),
            icon: const Icon(Icons.logout),
            onPressed: widget.onLeave,
          ),
        ],
      ),
      body: TowerBackdrop(
        floor: run.floor,
        stage: TowerBonfireStage(
          key: ValueKey('market_${run.seed}_${run.floor}'),
          band: band,
          raceId: run.raceId,
          professionId: run.professionId,
          merchants: [
            for (final i in sellers)
              towerKeeperSheet(
                widget.market.stalls[i].keeper == TowerStallKeeper.trader
                    ? TowerKeeper.bearded
                    : TowerKeeper.hooded,
              ),
          ],
        ),
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: TowerFloorHeader(run: run, floor: run.floor),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: _Tag(
                      tr(ref, 'tower_market_hint'),
                      key: const Key('tower_market_hint'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: OutlinedButton(
                      key: const Key('tower_market_leave'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: inkPaper,
                        backgroundColor: inkBlack,
                        side: const BorderSide(color: inkPaper),
                      ),
                      onPressed: widget.onLeave,
                      child: Text(
                        tr(
                          ref,
                          towerKeyFor(
                            'tower_merchant_leave',
                            descent: run.isDescent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // A tap target, a ring and a name under each merchant.
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, box) {
                  final spots = towerMerchantSpots(
                    box.biggest,
                    band,
                    sellers.length,
                  );
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final (k, i) in sellers.indexed)
                        Positioned(
                          left: spots[k].dx - 46,
                          top: spots[k].dy - 86,
                          width: 92,
                          child: _Merchant(
                            key: Key('tower_stall_$i'),
                            name: _stallName(
                              ref,
                              widget.market.stalls[i].keeper,
                            ),
                            selected: _open == i,
                            note: widget.market.stalls[i].soldOut
                                ? tr(ref, 'tower_market_sold')
                                : null,
                            onTap: () => _openStall(i),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {super.key, this.selected = false});

  final String text;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: inkBlack,
          border: Border.all(color: selected ? inkRed : inkSlate),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: InkFonts.prose,
            fontSize: 12,
            color: inkPaper,
          ),
        ),
      );
}

/// One merchant by the fire: a thin ring round him (the tap hint), his name
/// under it; a tap opens his goods.
class _Merchant extends StatelessWidget {
  const _Merchant({
    super.key,
    required this.name,
    required this.selected,
    required this.onTap,
    this.note,
  });

  final String name;
  final bool selected;
  final String? note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? inkRed : inkPaper.withValues(alpha: 0.55),
                  width: selected ? 2 : 1.5,
                ),
              ),
            ),
            const SizedBox(height: 6),
            _Tag(name, selected: selected),
            if (note != null) ...[
              const SizedBox(height: 2),
              Text(
                note!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: InkFonts.prose,
                  fontSize: 10,
                  color: inkGrey,
                ),
              ),
            ],
          ],
        ),
      );
}

// The stall's wood: warm browns, a cream cloth and a rust red (no violet).
const Color _woodDark = Color(0xFF2A1A10);
const Color _woodMid = Color(0xFF5A3921);
const Color _woodLight = Color(0xFF8A5A33);
const Color _woodCream = Color(0xFFEADFC2);
const Color _clothRust = Color(0xFFA2452E);

/// The ink of the name on the parchment sign.
const Color _woodSignInk = Color(0xFF3A2414);

/// Art's wood frame (art/handoff/shop-wood, in assets/visuals/ui/).
const String _shopAwning = 'assets/visuals/ui/shop_awning.png';
const String _shopSign = 'assets/visuals/ui/shop_sign.png';
const String _shopPost = 'assets/visuals/ui/shop_post.png';
const String _shopCounter = 'assets/visuals/ui/shop_counter.png';
const String _shopCap = 'assets/visuals/ui/shop_corner_cap.png';

CustomPainter _awning() => const _AwningPainter();
CustomPainter _signWood() => const _WoodPainter();
CustomPainter _postWood() => const _WoodPainter();
CustomPainter _counterWood() => const _WoodPainter();

/// A dark corner cap at the end of the counter (28 px: Art's 14 at x2).
class _ShopCap extends StatelessWidget {
  const _ShopCap();

  @override
  Widget build(BuildContext context) => const PixelTile(
        asset: _shopCap,
        fallback: _counterWood,
        child: SizedBox(width: 28, height: 28),
      );
}

/// A plank of pixel wood drawn by code (the fallback of Art's pieces): seams,
/// grain and a nail at each end.
class _WoodPainter extends CustomPainter {
  const _WoodPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()..color = _woodMid;
    canvas.drawRect(Offset.zero & size, base);
    // Planks of 19 px with a dark seam between them, and a lighter top edge.
    const plank = 19.0;
    final seam = Paint()
      ..color = const Color(0xFF2E1B10)
      ..strokeWidth = 2;
    final hi = Paint()..color = _woodLight;
    final grain = Paint()..color = const Color(0xFF6D4627);
    var seed = 7;
    int next() => seed = (seed * 1103515245 + 12345) & 0x7fffffff;

    for (var y = 0.0; y < size.height; y += plank) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2), hi);
      if (y > 0) canvas.drawLine(Offset(0, y), Offset(size.width, y), seam);
      for (var k = 0; k < size.width / 22; k++) {
        final gx = (next() % size.width.floor()).toDouble();
        final gy = y + 4 + (next() % 11);
        canvas.drawRect(
          Rect.fromLTWH(gx, gy, 6 + (next() % 10).toDouble(), 1),
          grain,
        );
      }
    }
    // The outer border, dark.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = const Color(0xFF2E1B10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // A nail near each end of the plank.
    final nail = Paint()..color = const Color(0xFFC9BA98);
    final shade = Paint()..color = const Color(0xFF1C1008);
    for (final x in [7.0, size.width - 10]) {
      final y = size.height / 2 - 1.5;
      canvas.drawRect(Rect.fromLTWH(x, y + 1, 3, 3), shade);
      canvas.drawRect(Rect.fromLTWH(x, y, 3, 3), nail);
    }
  }

  @override
  bool shouldRepaint(_WoodPainter old) => false;
}

/// A short striped cloth awning with a scalloped edge, over a wooden bar.
class _AwningPainter extends CustomPainter {
  const _AwningPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const stripe = 22.0;
    final w = size.width;
    final cloth = size.height - 8;
    for (var x = 0.0, n = 0; x < w; x += stripe, n++) {
      final c = Paint()..color = n.isEven ? _woodCream : _clothRust;
      final sw = (x + stripe > w) ? w - x : stripe;
      canvas.drawRect(Rect.fromLTWH(x, 0, sw, cloth), c);
      // The scallop under each stripe.
      canvas.drawArc(
        Rect.fromLTWH(x, cloth - sw / 2, sw, sw),
        0,
        3.14159,
        true,
        c,
      );
    }
    // The shade under the scallops and the wooden bar on top.
    canvas.drawRect(Rect.fromLTWH(0, 0, w, 4), Paint()..color = _woodMid);
    canvas.drawRect(
      Rect.fromLTWH(0, 4, w, 1.5),
      Paint()..color = const Color(0xFF2E1B10),
    );
  }

  @override
  bool shouldRepaint(_AwningPainter old) => false;
}
