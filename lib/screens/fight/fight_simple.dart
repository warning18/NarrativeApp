part of '../fight_screen.dart';

/// The simple fight page for every ordinary Tower and Descent fight (the
/// user's layout, 24 Dec 2026): the hero seen from behind at the bottom, the
/// foes facing us on the fight's plate, one plate of name, health and next
/// blow per foe, and the dark strip under the ground for the die. Look only:
/// the rules, the numbers, the dice and the foes' turns are the fight's own,
/// this page calls the same handlers as today's page.
///
/// The one switch: on by default (build with `--dart-define=SIMPLE_FIGHT=false`
/// for today's page). Story fights and the practice fight keep today's page
/// whatever it says; the giants keep their own page (fight_colossus.dart).
/// The colours of the fight pages' thin lines, tags and text (the simple page
/// and the giants' page share them).
// (They live in fight_page_style.dart, imported by fight_screen.dart.)

bool simpleFightPage =
    const bool.fromEnvironment('SIMPLE_FIGHT', defaultValue: true);

/// How big the scene's figures stand (1: hero about 4.5 px per image pixel on
/// a tall phone; less is a smaller, less crowded scene).
double simpleSceneScale =
    const int.fromEnvironment('SIMPLE_SCALE_PCT', defaultValue: 100) / 100;

/// The scene's size step: 0 today's, 1 about -15%, 2 about -25% (the hero and
/// the foes shrink together, each to a whole number of device pixels per image
/// pixel so the pixel art stays clean).
int simpleSceneStep = const int.fromEnvironment('SIMPLE_STEP', defaultValue: 2);

/// What the smaller figures give back to the die strip (dp): the spells list
/// there gets it. The foes (and their plates) stand that much higher, as the
/// hero does, so the gap between them stays and the scene never moves when
/// the list opens.
const _stepRoom = [0.0, 14.0, 26.0];

/// The step really used on a screen of [dpr] device pixels per dp: below 2
/// (a tablet at 1x, an old phone) the base sizes, since a whole device pixel
/// per image pixel would draw the figures at half size.
int simpleStepFor(double dpr) => dpr < 2 ? 0 : simpleSceneStep;
const _heroStepFactor = [1.0, 0.85, 0.72];
const _foeStepFactor = [1.0, 0.80, 0.75];

/// The die strip's height on this screen (the weather stops above it).
double simpleStripHeightOf(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom +
    simpleDieZoneOf(simplePageHeightOf(context),
        step: simpleStepFor(MediaQuery.devicePixelRatioOf(context)));

/// The height the fight page really has: the app's root (main.dart) tells
/// every page its room, less the status and navigation bars and the 12 dp it
/// keeps at the foot, so a place counted from it is the place on the screen.
double simplePageHeightOf(BuildContext context) =>
    MediaQuery.sizeOf(context).height;

/// The hero's size on the simple page, in dp per image pixel: a little smaller
/// under 700 dp high (the user, 24 Dec 2026: 0.83), today's size above.
double simpleHeroPxOf(double screenHeight) => screenHeight < 700 ? 2.0 : 2.4;

/// The die's frame (dp) on the simple page: smaller under 700 dp, today's above.
double simpleDieSizeOf(double screenHeight) => screenHeight < 700 ? 76.0 : 96.0;

/// How far the foes and their plates stand higher than the plate's floor line
/// on a tall screen (dp): the wall above has room, and the hero's head keeps a
/// clear gap from every foe's feet (about 20 at 800, 32 at 900; none under 700).
double simpleFoeLiftOf(double screenHeight) =>
    screenHeight < 700 ? 0.0 : 8.0 + (screenHeight - 700) * 0.12;

/// The dice zone's height (dp) on the simple page.
double simpleDieZoneOf(double screenHeight, {int? step}) =>
    ((screenHeight < 700 ? 208.0 : max(228.0, screenHeight * 0.27)) +
        _stepRoom[step ?? simpleSceneStep]) *
    simpleStripShare;

/// A thin dark outline for the gauges' words on the paving (no plate): four
/// hard shadows a pixel off.
const List<Shadow> gaugeOutline = [
  Shadow(color: Color(0xE605060A), offset: Offset(1, 0), blurRadius: 1),
  Shadow(color: Color(0xE605060A), offset: Offset(-1, 0), blurRadius: 1),
  Shadow(color: Color(0xE605060A), offset: Offset(0, 1), blurRadius: 1),
  Shadow(color: Color(0xE605060A), offset: Offset(0, -1), blurRadius: 1),
];

/// The die strip's share of its old height (the user, 26 December: "reduce the
/// zone by 0.75"): the scene gets the rest, the die keeps its size.
const double simpleStripShare = 0.75;

/// Whether a fight uses the simple page: only the Tower's and the Descent's
/// (their modifiers), never against a giant alone. The practice fight too
/// (#1747: it teaches this page; [tutorial] is kept for its callers).
bool simpleFightPageOf(
        {required bool tower, required bool giant, bool tutorial = false}) =>
    simpleFightPage && tower && !giant;

/// Where the far floor of each fight plate is: its height as a fraction of the
/// plate's, and the left and right limits of where a foe may stand, as
/// fractions of its width (Art's fight-view-plates table, read by eye, plus
/// the three band plates by hand). A plate not listed gets [_farDefault].
typedef FarFloor = ({double y, double left, double right, List<double>? three});
const FarFloor _farDefault = (y: .66, left: .25, right: .75, three: null);
const Map<String, FarFloor> _farFloor = {
  'plate_c6': (y: 203 / 320, left: 50 / 180, right: 130 / 180, three: null),
  'tower_band1': (y: .60, left: .3, right: .8, three: null),
  'tower_band2': (y: 192 / 320, left: 42 / 180, right: 138 / 180, three: null),
  'tower_band3': (y: 172 / 320, left: 52 / 180, right: 128 / 180, three: null),
  // Laid by its wall line as the new plates are (2.10.569).
  'tower_ward5': (y: 178 / 320, left: 25 / 180, right: 155 / 180, three: null),
  'plate_x3': (y: 208 / 320, left: 45 / 180, right: 135 / 180, three: null),
  'plate_r14': (y: 200 / 320, left: 60 / 180, right: 120 / 180, three: null),
  'tower_boss10': (y: 205 / 320, left: 48 / 180, right: 132 / 180, three: null),
  'plate_x1': (y: 178 / 320, left: 55 / 180, right: 125 / 180, three: null),
  'plate_x2': (y: 205 / 320, left: 45 / 180, right: 135 / 180, three: null),
  'plate_h3': (y: .72, left: .36, right: .64, three: null),
  // Art's generated plates for the page's camera (fight-view-generated): the
  // far standing place at about 59% and the free floor's limits there.
  'gen_t1': (y: 178 / 320, left: 46 / 180, right: 134 / 180, three: null),
  'gen_t2': (y: 178 / 320, left: 40 / 180, right: 140 / 180, three: null),
  'gen_t3': (y: 178 / 320, left: 44 / 180, right: 136 / 180, three: null),
  'gen_t4': (y: 178 / 320, left: 35 / 180, right: 137 / 180, three: null),
  'gen_t15': (y: 178 / 320, left: 50 / 180, right: 130 / 180, three: null),
  'gen_t25': (y: 178 / 320, left: 44 / 180, right: 132 / 180, three: null),
  'gen_d1': (y: 178 / 320, left: 36 / 180, right: 144 / 180, three: null),
  'gen_d2': (y: 178 / 320, left: 31 / 180, right: 149 / 180, three: null),
  'gen_d3': (y: 178 / 320, left: 36 / 180, right: 144 / 180, three: null),
  'gen_d4': (y: 178 / 320, left: 46 / 180, right: 129 / 180, three: null),
  'descent_hall': (y: .72, left: .38, right: .62, three: null),
  'descent_nave': (y: .75, left: .30, right: .70, three: null),
  // The brutalist plates of the 30 floors (tower_brutal_plates.dart): the foes
  // keep the stand of Art's page plates, and the plate is drawn with its own
  // floor under their feet (anchor B), its free floor about the same width.
  'roots_crushing': (
    y: 178 / 320,
    left: 46 / 180,
    right: 134 / 180,
    three: null
  ),
  'roots_vast': (y: 178 / 320, left: 46 / 180, right: 134 / 180, three: null),
  'wells_crushing': (
    y: 178 / 320,
    left: 46 / 180,
    right: 134 / 180,
    three: null
  ),
  'wells_vast': (y: 178 / 320, left: 46 / 180, right: 134 / 180, three: null),
  'galleries_crushing': (
    y: 178 / 320,
    left: 46 / 180,
    right: 134 / 180,
    three: null
  ),
  'galleries_vast': (
    y: 178 / 320,
    left: 46 / 180,
    right: 134 / 180,
    three: null
  ),
  'shaft_crushing': (
    y: 178 / 320,
    left: 46 / 180,
    right: 134 / 180,
    three: null
  ),
  'shaft_vast': (y: 178 / 320, left: 46 / 180, right: 134 / 180, three: null),
  'outerwall_crushing': (
    y: 178 / 320,
    left: 46 / 180,
    right: 134 / 180,
    three: null
  ),
  'outerwall_vast': (
    y: 178 / 320,
    left: 46 / 180,
    right: 134 / 180,
    three: null
  ),
  'crown_crushing': (
    y: 178 / 320,
    left: 46 / 180,
    right: 134 / 180,
    three: null
  ),
  'crown_vast': (y: 178 / 320, left: 46 / 180, right: 134 / 180, three: null),
};

/// How far into the floor the foes stand: the share of the way from the
/// plate's far floor line (the wall's foot) towards the hero's feet, by
/// plate (its file name); [simpleStandDefault] for the others.
const double simpleStandDefault = .25;
const Map<String, double> _stand = {};

/// The foes' share of the way into the floor on the plate at [asset].
double simpleStandOf(String asset) =>
    _stand[asset.split('/').last.replaceAll('.png', '')] ?? simpleStandDefault;

/// The far floor of the plate at [asset] (its file name, no extension).
FarFloor farFloorOf(String asset) =>
    _farFloor[asset.split('/').last.replaceAll('.png', '')] ?? _farDefault;

/// The plate version C fights on, where it is not today's: Art's best plate
/// per zone (art/handoff/fight-view-plates); null keeps today's.
String? simpleFightPlate({required int floor, required bool descent}) {
  if (!simpleFightPage) return null;
  const t = 'assets/visuals/tower_plates';
  const d = 'assets/visuals/descent';
  if (descent) {
    return switch (floor) {
      >= 24 => null,
      >= 19 => '$d/gen_d4.png',
      >= 13 => '$d/gen_d3.png',
      >= 9 => '$d/gen_d2.png',
      _ => '$d/gen_d1.png',
    };
  }
  if (towerBrutalFightPlate(floor) case final brutal?) return brutal;
  return switch (floor) {
    5 || 10 || 20 || 30 => null,
    15 => '$t/gen_t15.png',
    25 => '$t/gen_t25.png',
    < 10 => '$t/gen_t1.png',
    < 15 => '$t/gen_t2.png',
    < 20 => '$t/gen_t3.png',
    _ => '$t/gen_t4.png',
  };
}

/// Art's front (south) views for the foes that had only a side view
/// (assets/visuals/foes_front): the new page shows every foe facing us.
String? _frontAssetOf(String enemyId) {
  const dir = 'assets/visuals/foes_front';
  return _frontIds.contains(enemyId) ? '$dir/${enemyId}_south.png' : null;
}

/// The thin slanted line across the scene between the foes and the hero.
const bool fightSlantLine = false;

const Set<String> _frontIds = {
  'white_soldier',
  'wreck_scavenger',
  'angel_sentinel',
  'bone_sexton',
  'catacomb_ghoul',
  'cultist_acolyte',
  'demon_imp',
  'drowned_pilgrim',
  'harbor_rat',
  'hollow_reflection',
  'inquisition_auxiliary',
  'inquisition_soldier',
  'inquisition_warden',
  'slum_thug',
  'street_bandit',
  'unmade_knight',
  'void_hound',
  'void_wisp',
  // The practice fight's straw dummy (Art, #1747).
  'practice_dummy',
};

/// How tall, in image pixels, the foes whose sprite stands above the 54 px
/// the plates were laid out for really are (the figure's own rectangle, hood
/// and horns included): a plate stands over the real top, never over it. Foes
/// not listed are 54 or less. test/ux_foe_tops_test.dart checks every foe.
const Map<String, int> foeTallPx = {
  'white_admiral': 61,
  'claimant_morrow': 60,
  'tear_spawn': 60,
  'cultist_acolyte': 60,
  'rat_matriarch': 58,
  'void_sovereign': 58,
  'plague_hound': 58,
  'harbor_rat': 57,
  'iron_golem': 56,
  'void_hound': 55,
};

/// A foe sprite's height in image pixels for the plates' place (54 at least).
double foeTopPxOf(String enemyId) =>
    max(54, foeTallPx[enemyId] ?? 54).toDouble();

/// The figures' own colours, never the Tower ink's grey: loaded plain, with the
/// rectangle the figure fills.
final Map<String, Future<BossFrame>> _plainFrames = {};

/// The pictures already decoded: drawn on the page's first frame, with no
/// frame of an empty place while a future answers (2.10.523, the user: hero
/// and foes always visible).
final Map<String, BossFrame> _plainFramesDone = {};

/// Forgets every decoded figure (tests: the first frame without a cache).
@visibleForTesting
void resetFightFigures() {
  _plainFrames.clear();
  _plainFramesDone.clear();
}

/// Decodes the pictures of a fight to come (by the fire, while the player
/// rests): the hero of [raceId] and [callingId] seen from behind, and the
/// foes [enemyIds] facing us. Nothing in the game waits on it (a test may).
Future<void> precacheFightFigures(
    {required String raceId,
    required String callingId,
    required Iterable<String> enemyIds}) {
  // The chosen hero's own back view first (as the page draws it).
  final hero = heroDollNorthAsset(raceId, callingId) ??
      heroNorthAsset(heroWalkName(raceId, callingId)) ??
      'assets/visuals/colossus/hero_back.png';
  return Future.wait([
    for (final asset in [
      hero,
      for (final id in enemyIds)
        bossSouthAsset(id) ??
            _frontAssetOf(id) ??
            enemyFightSprite(id)?.idleAsset,
    ])
      if (asset != null) _plainFrameOf(asset),
  ]).then((_) {}, onError: (_) {});
}

Future<BossFrame> _plainFrameOf(String asset) =>
    cachedFuture(_plainFrames, asset, () async {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      final bytes = (await image.toByteData())!.buffer.asUint8List();
      var minX = image.width, minY = image.height, maxX = -1, maxY = -1;
      var lum = 0.0, seen = 0;
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          final i = (y * image.width + x) * 4;
          if (bytes[i + 3] > 8) {
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
            lum += (0.2126 * bytes[i] +
                    0.7152 * bytes[i + 1] +
                    0.0722 * bytes[i + 2]) /
                255;
            seen++;
          }
        }
      }
      final box = maxX < 0
          ? Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble())
          : Rect.fromLTRB(
              minX.toDouble(), minY.toDouble(), maxX + 1.0, maxY + 1.0);
      return _plainFramesDone[asset] =
          BossFrame(image, box, dark: seen > 0 && lum / seen < darkFigureLimit);
    });

extension _FightSimple on _FightScreenState {
  /// The win's moment shows: the fight is won (in the Tower, with loot to
  /// show: and settled, the blow that felled the foe played out).
  bool get _winShown =>
      _over && _won && (widget.towerWinLoot == null || _settled);

  /// The Tower's win has cleared the field: no foe, no plate (a felled boss
  /// or guardian included) stands behind the word, the packets and the coins.
  bool get _winClears => _winShown && widget.towerWinLoot != null;

  /// The win: the word, and (in the Tower) the packet and the coins.
  Widget _winMoment(Size box, TextStyle Function(double, {Color c}) ts) {
    final loot = widget.towerWinLoot?.call();
    final tower = widget.towerWinLoot != null;
    final word = DecoratedBox(
        decoration: BoxDecoration(
            color: fxBacking, borderRadius: BorderRadius.circular(6)),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Text(tr(ref, 'victory_prefix'),
                key: const Key('simple_victory_word'),
                style: ts(tower ? 34 : 28, c: tower ? inkGold : fxPaper))));
    return Positioned(
        left: 0,
        right: 0,
        top: box.height * .30,
        child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 350),
                builder: (context, t, child) =>
                    Opacity(opacity: t, child: child),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Center(child: word),
                  if (loot != null) ...[
                    const SizedBox(height: 14),
                    // As many sealed packets as the next page offers, side by
                    // side, small when there are several: the choice is
                    // announced.
                    if (loot.packets.isNotEmpty)
                      Row(
                          key: const Key('simple_win_packets'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final (i, asset) in loot.packets.indexed) ...[
                              if (i > 0) const SizedBox(width: 10),
                              Image.asset(asset,
                                  key: Key('simple_win_packet_$i'),
                                  height: loot.packets.length == 1 ? 96 : 66,
                                  filterQuality: FilterQuality.none),
                            ],
                          ]),
                    if (loot.coins > 0) ...[
                      const SizedBox(height: 8),
                      DecoratedBox(
                          decoration: BoxDecoration(
                              color: fxBacking,
                              borderRadius: BorderRadius.circular(4)),
                          child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              child: Row(
                                  key: const Key('simple_win_coins'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const TowerCoinDisc(),
                                    const SizedBox(width: 6),
                                    Text('+${loot.coins}',
                                        style: ts(16, c: fxPaper)),
                                  ]))),
                    ],
                  ],
                ]))));
  }

  /// A first climb before Vica has shown the odds (floors 1 and 2): the weather
  /// and the unread blows wait, as on today's page (the Tower's modifiers, not
  /// the panel style: this page is built above it).
  bool get _simpleNewcomer =>
      widget.modifiers.tower && !towerShows(ref, 'odds');

  bool get _simple => simpleFightPageOf(
      tower: widget.modifiers.tower,
      giant: _colossus != null,
      tutorial: widget.modifiers.tutorial);

  Widget _buildSimpleBattle(
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    PlayerSession session,
  ) =>
      // Laid out in the room the page really has: the app's SafeArea takes the
      // status and navigation bars (and 12 dp) off the screen, and every place
      // is counted from this box, never from the screen's size.
      LayoutBuilder(
          builder: (context, c) =>
              _buildSimpleBattleIn(c.biggest, dice, skills, items, session));

  Widget _buildSimpleBattleIn(
    Size box,
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    PlayerSession session,
  ) {
    _pageBox = box;
    _vfx.powerScale = 3.0;
    final acting = _actingParty;
    final hero = _party.firstWhere((m) => m.isPlayer, orElse: () => _party[0]);
    final plan = _shownPlan(skills, items, ref.watch(appLanguageProvider));
    final preview = plan.previews[hero.id];
    final canLock = _awaitingDecision && !_rolling && _rollCount < _rollCap;
    final anyDie = acting.any((m) =>
        m.equippedDiceId != null &&
        (((dice[m.equippedDiceId] as Map<String, dynamic>?)?['faces'] as List?)
                ?.isNotEmpty ??
            false));
    final rollsLeft = max(0, _rollCap - _rollCount);
    final allLocked = acting.isNotEmpty &&
        acting.every((a) => _lockedActorIds.contains(a.id));
    final heroBlow =
        _awaitingDecision && !_rolling && preview != null ? preview.shown : 0;
    final pad = MediaQuery.paddingOf(context);
    final tight = box.height < 700;
    final dieZone = _dieZoneOf(box);
    final ground = box.height - pad.bottom - dieZone - (tight ? 12 : 34);
    final foes = _enemies;
    final aimed = _towerAimedFigure();
    final foeActing = _foeActing;
    final foesTurn = _foePhase || _foeTurn || _foeFlying || _foeActing != null;

    TextStyle ts(double s, {Color c = fxPaper}) => _simpleText(s, c);
    final strip = _buildSimpleStrip(session, skills, items, ts);

    final turnTop = pad.top +
        42 +
        (_floorWord() == null ? 0 : 28) +
        (_stackedRuleTags(box, ts).isEmpty ? 0 : 28);
    _checkTurnWord(turnTop, _turnWordWidth(ts));
    final stage =
        Stack(key: _pageStackKey, clipBehavior: Clip.hardEdge, children: [
      // The sky is cropped first on a short screen (the plate grows a little
      // and loses its top), so the scene gives room to the buttons.
      Positioned(
          left: 0,
          right: 0,
          top: -_cropOf(box),
          bottom: 0,
          // A brutalist plate lands its floor on the foes' feet.
          child: _buildBackdrop(
              veil: 0, plateFloorY: _groundOf(box).wall + _cropOf(box))),
      if (_heritageSkyTint() case final tint?)
        Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: pad.bottom + dieZone,
            child: tint),
      // The sky tints the plate only, never the figures, lines or die.
      // Weather and atmosphere stop at the die strip.
      Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: pad.bottom + dieZone,
          // It fades out over its last 160 dp: clear by the strip's top edge, so
          // the die, the words and the buttons read as in clear weather.
          child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [
                        0,
                        (1 - 160 / max(160.0, r.height)),
                        1
                      ],
                      colors: const [
                        Colors.white,
                        Colors.white,
                        Colors.transparent
                      ]).createShader(r),
              child: ClipRect(
                  child: Stack(children: [
                Positioned.fill(child: _buildAnomalyAtmosphere()),
                Positioned.fill(child: _buildWeatherOverlay()),
                Positioned.fill(child: _towerStorm()),
              ])))),
      ..._sceneFigures(box, pad, ground, aimed, items, ts),
      // The slanted cut: one pale line just under the foes' feet (off for
      // now: the user found it split the screen; nothing else depends on it).
      if (fightSlantLine) FightSlantCut(midY: _farOf(box) + 26),
      ..._simplePlates(box, pad, dieZone, aimed, heroBlow, preview, items),
      // The goblin's weapon beside the hero (2.10.567; goblin_machine.dart).
      ..._goblinStage(box, pad),
      // Allies keep their thin line (no plate yet).
      for (final m in _party.where((m) => !m.isPlayer))
        _SimpleFollow(
            key: ValueKey('simple_line_ally_${m.id}'),
            figure: _figureKey(m.id),
            builder: (rect) => _simpleLabel(
                rect,
                _simpleLine(m.currentHealth, m.maxHealth,
                    w: 48,
                    guard: m.block > 0 ? 1 : 0,
                    afflictions: m.statusEffects.length,
                    statusNames: _statusNames(m.statusEffects),
                    number: true,
                    ts: ts,
                    dim: m.isKnockedOut),
                gap: 6)),
      for (final e in foes)
        _SimpleFollow(
            key: ValueKey('simple_top_${e.key}'),
            figure: _figureKey(e.key),
            builder: (rect) => Positioned(
                left: rect.center.dx - 60,
                width: 120,
                top: rect.top - 50,
                height: 20,
                child: IgnorePointer(
                    child: SizedBox.expand(key: _foeTopKey(e.key))))),
      // The foe the picked die is aimed at: a gold frame.
      if (aimed != null && aimed.foe && aimed.index < foes.length)
        _SimpleFollow(
            key: ValueKey('simple_aimed_${foes[aimed.index].key}'),
            figure: _figureKey(foes[aimed.index].key),
            builder: (rect) => Positioned.fromRect(
                rect: rect.inflate(2),
                child: const IgnorePointer(
                    child: CustomPaint(
                        key: Key('simple_aimed_mark'),
                        painter: _CornersPainter(fxWindUp))))),
      // Whose blow it is: gold corners round the foe that acts.
      if (foeActing != null)
        for (final e in foes.where((e) => e.key == foeActing))
          _SimpleFollow(
              key: ValueKey('simple_acting_${e.key}'),
              figure: _figureKey(e.key),
              builder: (rect) => Positioned.fromRect(
                  rect: rect.inflate(2),
                  child: IgnorePointer(
                      child: CustomPaint(
                          key: Key('foe_die_acting_${e.key}'),
                          painter: const _CornersPainter(Color(0xFFE0B84C)))))),
      // (the rules' tags: see _stackedTags)
      // The sky and the anomaly: small chips in the top left corner.
      if (_sky.effectKey != null ||
          _anomalyChip() != null ||
          _floorWord() != null ||
          _firstTagShown)
        Positioned(
            // Beside the back arrow, on its line: the marks keep their height
            // (lower, they met the foes' plates at 360x640, QA).
            left: 8 + _backRoom,
            top: pad.top + 4,
            right: 64,
            child: Material(
                type: MaterialType.transparency,
                child: Align(
                    alignment: Alignment.topLeft,
                    // Large text grows the marks onto the foes' plates and
                    // the hint beside them: in a Tower fight they keep their
                    // size (the user, 2 Jan 2027, x1.3 at 360x640).
                    child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: widget.modifiers.tower ? 1.0 : 3.0,
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // The foes strike first (an ambush): the one dark
                              // tag, in the fire's words (2.10.522).
                              if (_firstTagShown)
                                Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: TowerRuleTag(
                                        tr(ref, 'condition_ambush_tag'),
                                        key: const Key('fight_first_tag'))),
                              // The floor on its own line, the weather and the
                              // anomaly under it: the plates never touch them.
                              if (_floorWord() case final f?)
                                FightCornerMarks(marks: [
                                  Text(f,
                                      key: const Key('simple_floor_tag'),
                                      style: ts(12, c: fxPaper)),
                                ]),
                              if (_sky.effectKey != null)
                                Padding(
                                    padding: EdgeInsets.only(
                                        top: _floorWord() == null ? 0 : 4),
                                    child: FightCornerMarks(marks: [
                                      // A first climb sees the weather when Vica presents it.
                                      if (_sky.effectKey != null &&
                                          (!_simpleNewcomer ||
                                              towerShows(ref, 'weather')))
                                        GestureDetector(
                                            key: const Key('simple_sky_tag'),
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => _fightNotice(context,
                                                icon: Icons.cloud_outlined,
                                                message: _skyTip() ?? ''),
                                            child: Text(
                                                tr(ref,
                                                    'weather_${_sky.kind.name}'),
                                                style: ts(12, c: fxSkyText))),
                                    ])),
                              // The rules at work (the Tide, a waiting Hex or
                              // Silence) stand under the weather when there is
                              // a line of marks: beside the turn word they lay
                              // on the foes' plates on a small phone.
                              if (_stackedRuleTags(box, ts) case final tags
                                  when tags.isNotEmpty)
                                Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: FightCornerMarks(
                                        key: const Key('simple_rule_tags'),
                                        marks: [
                                          for (final t in tags)
                                            _ruleTagMark(t, ts)
                                        ])),
                            ]))))),
      // The ground's anomaly: its square at full size, top right in the
      // corner above the plates (the page has no log button now), big enough
      // to read and to tap (the tap names it and says what it does).
      if (_anomalyChip() case final chip?)
        Positioned(
            // Left of the notes button's corner in a Tower fight, and of the
            // round (i) beside it: on its row, whole (QA's read of 2.10.566:
            // since 2.10.563 the (i) lay over it).
            right: widget.modifiers.tower ? _signRight : 8,
            top: pad.top + 4,
            child: Material(
                type: MaterialType.transparency,
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: fxBacking,
                        borderRadius: BorderRadius.circular(6)),
                    child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(
                                minWidth: 48, minHeight: 48),
                            child: chip))))),
      // The Tower: one line when a pack breaks (#1849), at the foot of the
      // scene, clear of the dice strip.
      if (widget.modifiers.tower)
        Positioned(
            left: 10,
            right: 10,
            bottom: pad.bottom + dieZone + 4,
            child: PackBreakLine(
                broken: _length.packBroken && _enemies.any((e) => e.fled),
                text: tr(ref, 'pack_breaks_log'))),
      // The foes' turn of a first fight: how to hurry it, once.
      if ((_foePhase || _foeTurn || _foeActing != null) &&
          !_over &&
          !ref.watch(hurryHintSeenProvider) &&
          _teaches &&
          _armHurryHint())
        Positioned(
            // Clear of the floor's name at large text (one line, its size
            // held, scaled down whole if it must be).
            left: 116,
            right: 64,
            top: pad.top + 6,
            child: IgnorePointer(
                child: Center(
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            color: fxBacking,
                            borderRadius: BorderRadius.circular(4)),
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            child: MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.0,
                                child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(tr(ref, 'simple_hurry_hint'),
                                        key: const Key('simple_hurry_hint'),
                                        maxLines: 1,
                                        softWrap: false,
                                        style: ts(12))))))))),
      // A first fight against two foes or more: how to aim, once.
      if (foes.length >= 2 &&
          _awaitingDecision &&
          _strikerIds().contains(_party
              .firstWhere((m) => m.isPlayer, orElse: () => _party[0])
              .id) &&
          !_rolling &&
          !_over &&
          !ref.watch(aimHintSeenProvider) &&
          _teaches)
        Positioned(
            // At the top, between the corner chips and the log: over no
            // health number, no figure. With a storm's sign on that row, the
            // line steps down under it.
            left: 96,
            // Clear of the round (i) in a Tower fight (at 360 it ran under).
            right: widget.modifiers.tower ? _signRight : 64,
            top: pad.top +
                (_anomalyChip() != null ? _signDrop : 6) +
                // Under the "foes strike first" tag, not over it.
                (_firstTagShown ? 34 : 0),
            child: IgnorePointer(
                child: Center(
                    child: IgnorePointer(
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                color: fxBacking,
                                borderRadius: BorderRadius.circular(4)),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 3),
                                // One row, scaled down if it must be: two
                                // rows met the plates at 360 with large text
                                // (QA's read of 2.10.566).
                                // (its size held, as the turn word's: a
                                // larger line met the middle plate of three).
                                child: MediaQuery.withClampedTextScaling(
                                    maxScaleFactor: 1.0,
                                    child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(tr(ref, 'simple_aim_hint'),
                                            key: const Key('simple_aim_hint'),
                                            maxLines: 1,
                                            softWrap: false,
                                            style: ts(12)))))))))),
      // A win says so before the page leaves: in the Tower, in gold where the
      // foe stood, over the packet that opens next and the coins it paid.
      if (_winShown) _winMoment(box, ts),
      // Whose turn: the foes' turn is named, "Your turn" while Roll waits and
      // while the dice are on the table; nothing while a blow plays.
      Positioned(
          // At the left, under the corner marks: the plates stand in the
          // middle (and the anomaly sign sits above it).
          top: turnTop,
          left: 10,
          right: 60,
          child: IgnorePointer(
              child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.0,
                  child: Align(
                      alignment: Alignment.centerLeft,
                      child: _turnWordHidden
                          ? const SizedBox.shrink()
                          // Only the foes' turn is named: the lit button says
                          // it is yours.
                          : foesTurn
                              ? Text(tr(ref, 'simple_foe_turn'),
                                  key: const Key('simple_foe_turn'),
                                  style: ts(14, c: fxWindUp))
                              : const SizedBox.shrink())))),
      // The rules at work (a waiting Hex or Silence, the Tide), small tags
      // after the turn word: the Tide gives way first when the line is short.
      if (!_tagsStack)
        Positioned(
            top: pad.top + 42 + (_floorWord() == null ? 0 : 28),
            left: 10 +
                (_turnWordHidden || !foesTurn ? 0 : _turnWordWidth(ts) + 8),
            right: 60,
            child: Material(
                type: MaterialType.transparency,
                child: Builder(builder: (_) {
                  final tags = _ruleTagsFit(
                      box.width -
                          10 -
                          (_turnWordHidden || !foesTurn
                              ? 0
                              : _turnWordWidth(ts) + 8) -
                          60,
                      ts);
                  return tags.isEmpty
                      ? const SizedBox.shrink()
                      : FightCornerMarks(
                          key: const Key('simple_rule_tags'),
                          marks: [for (final t in tags) _ruleTagMark(t, ts)]);
                }))),
      if (_editWinButton(skills, items, pad) case final w?) w,
      // The dice zone: the dark strip under the ground (a win in the Tower
      // clears it: nothing is left to roll or cast).
      if (!_winClears)
        Positioned(
            key: const Key('simple_strip'),
            left: 0,
            right: 0,
            bottom: pad.bottom,
            height: dieZone,
            child: KeyedSubtree(
                key: _stripKey,
                child: DecoratedBox(
                    // No black slab: the page's own ground runs on under the
                    // strip, dark towards the foot and clear at its top edge
                    // (a gradual edge, no line between the scene and the die).
                    decoration: const BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [
                          0.0,
                          0.3,
                          1.0
                        ],
                            colors: [
                          Color(0x00080810),
                          Color(0x70080810),
                          Color(0xBA080810)
                        ])),
                    child: Material(
                        type: MaterialType.transparency,
                        child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.0,
                            child: Stack(children: [
                              // 2. Reroll, the die, Confirm and 3. the outcome
                              // under the die fill the strip down to 4. the row
                              // of buttons; 1. the calling's gauge at the left
                              // and the mana at the right lie over the die's
                              // free top corners (the die keeps its size).
                              // The whole strip's width, whatever the die row holds:
                              // the buttons never move between the turns.
                              Positioned.fill(
                                  child: Column(children: [
                                Expanded(
                                    child: _buildSimpleDice(
                                        acting,
                                        dice,
                                        skills,
                                        items,
                                        canLock,
                                        anyDie,
                                        rollsLeft,
                                        allLocked,
                                        preview,
                                        heroBlow,
                                        ts,
                                        tight)),
                                if (strip.buttons case final b?)
                                  Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          12, 0, 12, 0),
                                      child: b),
                              ])),
                              Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      child: strip.top)),
                            ])))))),
      // After the foes' turn: what the ground did and what struck you, until
      // the next roll. Its own place in the die strip's top row (drawn after
      // the strip, so it is not veiled): never over a foe.
      if ((_strikes.isNotEmpty ||
              _notesNow().isNotEmpty ||
              _foeNotesNow().isNotEmpty) &&
          !_rolling &&
          !_awaitingDecision &&
          !_foesBusy)
        Positioned(
            // Between rounds, left of the die (where Reroll stands later;
            // nothing is there before the roll), under the gauge row: clear
            // of every gauge and of the foes. Words wrap to the cell.
            left: 8,
            width: max(90.0, box.width / 2 - 52),
            top: box.height - pad.bottom - dieZone + 46,
            height: max(40.0, dieZone - 46 - 58),
            child: IgnorePointer(
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: _struckBlock(ts,
                        onStrip: true, width: max(90.0, box.width / 2 - 52))))),
      // Potions and the like: rings, 44 dp to tap (a Tower win clears them).
      if (!_winClears)
        Positioned(
            right: 6,
            bottom: pad.bottom + dieZone + 2,
            child: Row(children: [
              if (_potionArmed && session.potionCount > 0)
                Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            color: fxBacking,
                            borderRadius: BorderRadius.circular(4)),
                        child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Text(
                                '${tr(ref, 'potion_button_prefix')} '
                                '+${_potionHealAmount + _potionBonus} '
                                '${tr(ref, 'health_label').toLowerCase()} · '
                                '${tr(ref, 'simple_tap_again_drink')}',
                                key: const Key('simple_potion_hint'),
                                style: ts(11))))),
              if (session.potionCount > 0)
                _simpleRing(
                    Icons.local_drink,
                    session.potionCount,
                    !_rolling && !_foesBusy,
                    _simplePotionTap,
                    tr(ref, 'potion_button_prefix'),
                    const Key('simple_potion'),
                    ts,
                    // Under half health: the glass lit (QA's newcomer
                    // review, finding 4; no Vica line).
                    lit: _party.first.currentHealth * 2 <
                        _party.first.maxHealth),
              if (_party.first.statusEffects.isNotEmpty &&
                  session.antidoteCount > 0) ...[
                const SizedBox(width: 4),
                _simpleRing(
                    Icons.healing,
                    session.antidoteCount,
                    !_rolling && !_foesBusy,
                    _useAntidote,
                    tr(ref, 'antidote_button_prefix'),
                    const Key('simple_antidote'),
                    ts),
              ],
            ])),
    ]);

    return PanelFxKeysScope(
        keys: _panelFxKeys,
        child: Stack(children: [
          Positioned.fill(child: stage),
          Positioned.fill(
              child: IgnorePointer(
                  child: CombatVfxLayer(
                      controller: _vfx,
                      reducedMotion:
                          MediaQuery.of(context).disableAnimations))),
          Positioned.fill(child: EffectWords(controller: _words)),
          if (_foePhase)
            Positioned.fill(
                child: GestureDetector(
                    key: const Key('colossus_foe_tap'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _foeTrayTap)),
          if (_foeActing != null)
            Positioned.fill(
                child: GestureDetector(
                    key: const Key('foe_turn_skip'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _skipFoeBeat)),
          if (_towerTapSkips)
            Positioned.fill(
                child: GestureDetector(
                    key: const Key('tower_tap_skip'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _towerTap)),
          if (_over && !_won && _settled) ..._buildTowerDeathMoment(),
          ..._directMarks(box, pad),
        ]));
  }

  /// The room the direct path's back arrow takes left of the corner marks.
  double get _backRoom => _directBack ? 40 : 0;

  /// A storm's sign in a Tower fight: its right edge left of the round (i)'s
  /// circle (the button's 48 at 46 from the edge, past the notes' slot, the circle 30 in its
  /// middle), 3 dp apart.
  static const double _signRight = feedbackSlotWidth + 2 + 9 + 30 + 3;

  /// The line to aim, under a storm's sign on the top row (the sign 54 high
  /// at 4 from the top, 2 below it: lower, it met the middle plate of three
  /// at 360x640).
  static const double _signDrop = 4 + 54 + 2;

  /// Whether the direct path's back arrow shows: before the first roll,
  /// Back leaves the fight and nothing is spent (FightScreen.onFirstRoll).
  bool get _directBack => _direct && !_committed && !_over;

  /// Whether the foes-strike-first tag shows: an ambush, its first round.
  bool get _firstTagShown =>
      widget.modifiers.tower &&
      _condition == BattlefieldCondition.ambush &&
      _roundsStarted <= 1 &&
      !_over;

  /// [die] with the swap mark on its top left corner, before the first roll of
  /// a fight that offers the hero's dice (FightScreen.dieSheet).
  /// [die] stands centred in the die row's square of [dieSize] + 16 (its
  /// slot in FightDieRow); the mark in its corner, inside it (a tap there is
  /// the mark's, never the gauge's under it).
  Widget _withSwapMark(Widget die, double dieSize) {
    if (widget.dieSheet == null || !_direct || _committed || _rollCount > 0) {
      return die;
    }
    return SizedBox.square(
        dimension: dieSize + 16,
        child: Stack(children: [
          Positioned.fill(child: Center(child: die)),
          // Top left: the calling's (i) stands right of the die (QA).
          Positioned(
              top: 0,
              left: 0,
              child: TowerDieSwapMark(
                  label: tr(ref, 'tower_die_swap'),
                  onTap: () => _update(() => _dieSheetOpen = true))),
        ]));
  }

  /// Quick resolve before the first roll: one gold line under Roll, when
  /// the foes are ones the hero beat often (_quickOffered).
  Widget? _directQuickLine(Map<String, dynamic> dice,
      Map<String, dynamic> skills, Map<String, dynamic> items) {
    if (!_direct || _committed || _rollCount > 0 || _quick) return null;
    if (!_quickOffered(ref.read(playerSessionProvider))) return null;
    return GestureDetector(
        key: const Key('quick_resolve_button'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _quickResolve(dice, skills, items),
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text('${tr(ref, 'quick_resolve_button')}  ›',
                style: _simpleText(13, fxWindUp))));
  }

  /// The direct path's own marks over the page: the back arrow alone in the
  /// top left corner, and the hero's dice in a sheet that stops under the
  /// hero's feet (he and his bar stay in sight).
  List<Widget> _directMarks(Size box, EdgeInsets pad) {
    final sheet = widget.dieSheet;
    final open = _dieSheetOpen && sheet != null && !_committed;
    final feet = box.height - pad.bottom - _dieZoneOf(box) - _heroGapOf(box);
    void close() => _update(() => _dieSheetOpen = false);
    return [
      // The notes keep a slot of the page's own in a Tower fight (it has no
      // title bar): their button is drawn under the status bar, top right,
      // not in it (QA's replay of 522).
      if (widget.modifiers.tower)
        const Positioned(left: 0, top: 0, child: FeedbackSlot()),
      // The (i) beside the notes: every effect of the fight, in words.
      if (widget.modifiers.tower) _glossaryButton(pad),
      if (_directBack)
        Positioned(
            left: 2,
            top: pad.top + 2,
            child: IconButton(
                key: const Key('fight_direct_back'),
                // 40 dp: clear of the rules' line under it.
                visualDensity: VisualDensity.compact,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back,
                    color: fxPaper,
                    shadows: [Shadow(color: Colors.black, blurRadius: 4)]))),
      if (open) ...[
        // A tap above the sheet puts it away.
        Positioned.fill(
            child: GestureDetector(
                key: const Key('tower_die_pick_away'),
                behavior: HitTestBehavior.opaque,
                onTap: close)),
        Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Builder(
                builder: (c) =>
                    sheet(c, max(120.0, box.height - feet - 2), close))),
      ],
    ];
  }

  /// Version C: the hero seen from behind, big, in the foreground at the
  /// bottom left; the foes facing us, smaller, up the scene in the distance;
  /// the allies small beside the hero.
  List<Widget> _sceneFigures(
      Size box,
      EdgeInsets pad,
      double ground,
      ({bool foe, int index})? aimed,
      Map<String, dynamic> items,
      TextStyle Function(double, {Color c}) ts) {
    final foes = _enemies;
    final hero = _party.firstWhere((m) => m.isPlayer, orElse: () => _party[0]);
    final sc = _sceneScales(box);
    final k = sc.k;
    final heroH = 44 * k;
    final kf = sc.kf;
    final feet = box.height - pad.bottom - _dieZoneOf(box) - _heroGapOf(box);
    final ids = heroIdsOf(context);
    final name = heroWalkName(ids.race, ids.calling);
    final native = _nativeHero();
    final heroAsset = native?.asset('north') ??
        heroDollNorthAsset(ids.race, ids.calling) ??
        heroNorthAsset(name) ??
        'assets/visuals/colossus/hero_back.png';
    // No crowding: one foe in the middle of the plate's limits, two well
    // apart, three spread over the whole width in a shallow triangle (the
    // middle one a little further back).
    Widget at(double cx, double feetY, Widget child, {double w = 320}) =>
        Positioned(
            left: cx - w / 2,
            width: w,
            top: feetY - box.height,
            height: box.height,
            child: Align(alignment: Alignment.bottomCenter, child: child));
    final spots = _foeSpots(box);
    return [
      // A flyer's small shadow stays on the floor under it.
      for (final (i, s) in spots.indexed)
        if (foePlaceOf(s.stance).shadow && i < foes.length)
          at(s.cx, s.floorY + 4, FoeGroundShadow(width: 24 * kf), w: 80),
      for (final (i, e) in foes.indexed)
        at(
            spots[i].cx,
            spots[i].feetY,
            FoeHover(
                amplitude: foePlaceOf(spots[i].stance).hover,
                phase: i * .37,
                child: AnimatedOpacity(
                    duration: Motion.slow,
                    // A foe that falls stays until the blow's effect has played.
                    opacity: e.fled
                        ? .4
                        : _foeStillShown(e)
                            ? 1
                            : 0,
                    child: GestureDetector(
                        key: Key('simple_foe_${e.key}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _simpleTapFoe(i),
                        child: KeyedSubtree(
                            key: _figureKey(e.key),
                            child: FigureAnchorMark(
                                figure: _figureKey(e.key),
                                ally: false,
                                child: KeyedSubtree(
                                    key: _enemyCardKey(e.key),
                                    child: FoeFlight(
                                        // A foe that runs says so (#1849).
                                        fled: widget.modifiers.tower && e.fled,
                                        word: tr(ref, 'foe_flees_word'),
                                        tag: tr(ref, 'foe_fled_tag'),
                                        child: _HitFlash(
                                            // The flash follows the bar: a
                                            // blow held for its impact frame
                                            // does not tint the foe early.
                                            hp: _shownHp(
                                                'e:${e.key}', e.currentHealth),
                                            child: _SceneFigure(
                                                shadow:
                                                    !foePlaceOf(spots[i].stance)
                                                        .shadow,
                                                asset: bossSouthAsset(
                                                        e.enemyId) ??
                                                    _frontAssetOf(e.enemyId) ??
                                                    enemyFightSprite(e.enemyId)
                                                        ?.idleAsset,
                                                k: kf)))))))))),
      // Allies stand small beside the hero.
      for (final (i, ally) in _party.where((m) => !m.isPlayer).indexed)
        at(
            box.width * .22 + heroH * .6 + 44.0 * i,
            feet,
            Opacity(
                opacity: ally.isKnockedOut ? .35 : 1,
                child: KeyedSubtree(
                    key: _figureKey(ally.id),
                    child: FigureAnchorMark(
                        figure: _figureKey(ally.id),
                        ally: true,
                        child: KeyedSubtree(
                            key: _memberCardKey(ally.id),
                            child: SizedBox(
                                width: 56,
                                height: heroH * .55,
                                child: FightFigures(
                                    allies: [_headIdFor(ally)],
                                    foes: const [],
                                    height: heroH * .55)))))),
            w: 80),
      // The drawn hero's contact shadow (the picture's own carries one).
      if (native != null)
        at(
            box.width * .22,
            feet + 3 * k,
            IgnorePointer(
                child: SizedBox(
                    width: native.halfWidth * 2 * k * .84,
                    height: 5 * k,
                    child: CustomPaint(
                        key: const Key('fight_contact_shadow'),
                        painter: FightContactShadowPainter(px: k)))),
            w: heroH * 1.2),
      at(
          box.width * .22,
          feet,
          GestureDetector(
              key: const Key('simple_hero'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _openHeroSheet(hero, items),
              child: KeyedSubtree(
                  key: _figureKey(hero.id),
                  child: FigureAnchorMark(
                      figure: _figureKey(hero.id),
                      ally: true,
                      child: KeyedSubtree(
                          key: _memberCardKey(hero.id),
                          child: _HitFlash(
                              hp: hero.currentHealth,
                              child: native == null
                                  ? _SceneFigure(asset: heroAsset, k: k)
                                  : PixelSnap(
                                      child: NativeHeroStand(
                                          figure: native,
                                          direction: 'north',
                                          k: k,
                                          still: _SceneFigure(
                                              asset: heroAsset,
                                              shadow: false,
                                              k: k * native.scale)))))))),
          w: heroH * 1.2),
    ];
  }

  void _openHeroSheet(_PartyMember hero, Map<String, dynamic> items) {
    final scaling = equipmentScalingBonusFor(
      hero.equippedItemIds,
      items,
      strength: hero.strength,
      dexterity: hero.dexterity,
      constitution: hero.constitution,
      intelligence: hero.intelligence,
    );
    _showTowerHeroSheet(
        hero,
        hero.armor +
            equipmentBonusFor(hero.equippedItemIds, items, 'armor') +
            scaling.armorBonus,
        hero.baseDamage +
            equipmentBonusFor(hero.equippedItemIds, items, 'attackDamage') +
            scaling.damageBonus,
        _partyEffectIcons(hero),
        items: items);
  }

  /// What a splash takes off [e] as its plate tells it: only the sure part
  /// when an element not tried on it yet may be resisted (#1918).
  int _splashLoss(_FacePreview? p, _EnemyMember e) {
    final shown = p?.shownOn(e) ?? 0;
    return shown <= 0 ? 0 : p!.sureLanded[e.key] ?? shown;
  }

  /// Whether the splash surely fells [e] (the KO rule included).
  bool _splashFells(_FacePreview? p, _EnemyMember e) {
    final sure = p?.sureLanded[e.key] ?? p?.shownOn(e) ?? 0;
    return sure > 0 &&
        (sure >= e.currentHealth ||
            executes(
                health: e.currentHealth - sure,
                maxHealth: e.maxHealth,
                boss: isBossEnemy(e.enemyId, e.data)));
  }

  /// The Tower's storm and sandstorm streaks (tower_sky_overlay.dart): the
  /// pages draw them here, in their own weather block, so they lie over the
  /// scene and never over a plate, a word, a button or the die strip (the
  /// TowerNight round the fight no longer draws them over the page).
  Widget _towerStorm() {
    final tower = FightPlateOverride.maybeOf(context);
    if (tower == null) return const SizedBox.shrink();
    final run = ref.watch(towerProvider).value?.run;
    final sky = towerSkyOfRun(run, tower.floor);
    if (!sky.storm) return const SizedBox.shrink();
    return IgnorePointer(
        child: RepaintBoundary(
            key: const Key('fight_storm'),
            child: TowerSkyOverlay(
                sky: sky,
                seed: run?.seed ?? 0,
                floor: tower.floor,
                drift: false)));
  }

  /// The turn word gives way to a foe's plate that would stand on it (a short
  /// room with two foes): "Your turn" says what the die strip says anyway.
  /// Measured after the layout, so the plates' real boxes decide.
  void _checkTurnWord(double top, double wordWidth) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final stack = _pageStackKey.currentContext?.findRenderObject();
      if (stack is! RenderBox || !stack.attached || !stack.hasSize) return;
      final word = Rect.fromLTWH(10, top, wordWidth, 18).inflate(3);
      var hit = false;
      for (final key in _plateBoxKeys.values) {
        final box = key.currentContext?.findRenderObject();
        if (box is! RenderBox || !box.attached || !box.hasSize) continue;
        final rect = MatrixUtils.transformRect(
            box.getTransformTo(stack), Offset.zero & box.size);
        if (rect.overlaps(word)) hit = true;
      }
      if (hit != _turnWordHidden) _update(() => _turnWordHidden = hit);
    });
  }

  /// The width of the foes' turn word, so the tags after it make room.
  double _turnWordWidth(TextStyle Function(double, {Color c}) ts) => [
        for (final k in const ['simple_foe_turn'])
          (TextPainter(
                  text: TextSpan(text: tr(ref, k), style: ts(14)),
                  textDirection: TextDirection.ltr,
                  maxLines: 1)
                ..layout())
              .width
      ].reduce(max);

  /// The rules at work that the old page shows as chips, said as small tags on
  /// the new pages: a waiting Hex (the best die is thrown again), Silence (the
  /// skills go quiet), and the Tide (from round 8 the blows grow, with its
  /// warning three rounds before). In the order they give way when the line is
  /// short: the last goes first (the Tide, then Silence, then the Hex).
  List<({String label, Color color, IconData icon, String tip})> _ruleTags() {
    final tags = <({String label, Color color, IconData icon, String tip})>[];
    if (_hexPending) {
      tags.add((
        label: tr(ref, 'tamper_hex'),
        color: Colors.deepPurple.shade200,
        icon: Icons.auto_fix_off,
        tip: tr(ref, 'tamper_hex_desc'),
      ));
    }
    if (_silenced || _silencePending) {
      tags.add((
        label: tr(ref, 'tamper_silence'),
        color: Colors.red.shade200,
        icon: Icons.volume_off,
        tip: tr(ref, 'tamper_silence_desc'),
      ));
    }
    final rs = _roundsStarted;
    final level = _tideNow;
    final boss = _enemies.any((e) => isBossEnemy(e.enemyId, e.data));
    String pct(double step, int n) => '${(step * n * 100).round()}';
    if (level > 0) {
      tags.add((
        label: tr(ref, 'tide_mark').replaceAll('{n}', '$level'),
        color: Colors.cyan.shade600,
        icon: Icons.waves,
        tip: tr(ref, 'tide_mark_tip')
            .replaceAll('{party}', pct(tidePartyStep, level))
            .replaceAll('{enemies}', '${_tideEnemyPercent(_roundsStarted)}'),
      ));
    } else if (_tideOn && tideStartRound - rs <= 3 && rs > 0) {
      tags.add((
        label: tr(ref, 'tide_soon_mark')
            .replaceAll('{n}', '${tideStartRound - rs}'),
        color: Colors.blueGrey.shade300,
        icon: Icons.waves,
        tip: tr(ref, 'tide_soon_tip')
            .replaceAll('{round}', '$tideStartRound')
            .replaceAll('{party}', pct(tidePartyStep, 1))
            .replaceAll(
                '{enemies}', pct(boss ? tideBossEnemyStep : tideEnemyStep, 1)),
      ));
    }
    return tags;
  }

  /// One rule tag as a mark: its words in its colour, a tap says what it is.
  Widget _ruleTagMark(
          ({String label, Color color, IconData icon, String tip}) t,
          TextStyle Function(double, {Color c}) ts) =>
      GestureDetector(
          key: Key('rule_tag_${t.icon.codePoint}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _fightNotice(context, icon: t.icon, message: t.tip),
          child: Text(t.label, style: ts(12, c: t.color)));

  /// Whether the rules' tags stand in the corner stack (under the weather and
  /// the floor's word) rather than beside the turn word.
  bool get _tagsStack => _floorWord() != null || _sky.effectKey != null;

  /// The rules' tags of the corner stack: those that fit the line there.
  List<({String label, Color color, IconData icon, String tip})>
      _stackedRuleTags(Size box, TextStyle Function(double, {Color c}) ts) =>
          _tagsStack ? _ruleTagsFit(box.width - 8 - 64, ts) : const [];

  /// The rule tags that fit in [room] dp (the Tide gives way first).
  List<({String label, Color color, IconData icon, String tip})> _ruleTagsFit(
      double room, TextStyle Function(double, {Color c}) ts) {
    final tags = _ruleTags();
    // A corner mark is its 12 dp text drawn 11/9 larger (FightCornerMarks: the
    // words read at 11 dp or more), on its own chip, 4 dp between.
    double width(({String label, Color color, IconData icon, String tip}) t) =>
        (TextPainter(
                    text: TextSpan(text: t.label, style: ts(12)),
                    textDirection: TextDirection.ltr,
                    textScaler: MediaQuery.textScalerOf(context))
                  ..layout())
                .width *
            11 /
            9 +
        8;
    while (tags.isNotEmpty &&
        tags.fold<double>(0, (a, t) => a + width(t)) > room) {
      tags.removeLast();
    }
    return tags;
  }

  /// Edit mode only: the button that wins the fight, as the old page's bar
  /// has it (in the Tower and the Descent only when edit mode was chosen).
  Widget? _editWinButton(
      Map<String, dynamic> skills, Map<String, dynamic> items, EdgeInsets pad) {
    if (ref.watch(appModeProvider) != AppMode.edit ||
        (widget.modifiers.tower && !ref.watch(appEditChosenProvider)) ||
        _over) {
      return null;
    }
    return Positioned(
        right: 60,
        top: pad.top + 6,
        child: Material(
            type: MaterialType.transparency,
            child: IconButton(
                key: const Key('simple_edit_win'),
                icon: const Icon(Icons.emoji_events_outlined,
                    size: 16, color: fxPaper),
                tooltip: tr(ref, 'edit_auto_win_tooltip'),
                visualDensity: VisualDensity.compact,
                onPressed: _rolling ? null : () => _autoWin(skills, items))));
  }

  /// The poison or the burn the hero's plate counts in its loss (Core's
  /// _heroLossSplit): its icon and its number, as the plates draw statuses.
  FightPlateStatus? _heroTickStatus(
      _PartyMember hero, Map<String, dynamic> items) {
    final split = _heroLossSplit(hero, items);
    final kind = split.tickKind;
    if (split.tick <= 0 || kind == null) return null;
    final burn = kind == StatusEffectType.burn;
    return FightPlateStatus(
        icon: burn ? Icons.local_fire_department : Icons.science_outlined,
        count: split.tick,
        color: burn ? Colors.deepOrangeAccent : Colors.lightGreenAccent,
        tip: tr(ref, 'status_${kind.name}_label'));
  }

  /// A fighter's statuses as the plates draw them: an icon, the turns left,
  /// the name for a long press.
  /// Oaths v2 on a foe's plate: the Mire's poison says how high it stacks
  /// ("2/4") in the Mire's colour, with its sign.
  List<FightPlateStatus> _oathFoeMarks(List<FightPlateStatus> marks) {
    final live = _oathLive;
    if (live == null || live.oath != TowerOath.mire) return marks;
    final sign = towerOathColour(ref, live.oath.name);
    return [
      for (final m in marks)
        m.icon == Icons.science_outlined
            ? m.withOath(cap: live.mireCap ?? 0, sign: sign)
            : m,
    ];
  }

  /// Oaths v2 on the hero's plate, discreet, in the sworn clan's colour: the
  /// Compact's Riposte waiting ("+5" by a shield) while it waits, the Crows'
  /// Momentum (its three steps to the burst, and the hits it still holds
  /// through). Nothing for the other oaths (their gain is in the numbers).
  List<FightPlateStatus> _oathHeroMarks() {
    final live = _oathLive;
    if (live == null) return const [];
    final sign = towerOathColour(ref, live.oath.name);
    switch (live.oath) {
      case TowerOath.compact:
        if (live.riposteReady <= 0) return const [];
        return [
          FightPlateStatus(
              icon: Icons.shield,
              count: live.riposteReady,
              prefix: '+',
              color: sign,
              sign: sign,
              tip: tr(ref, 'tower_oath_tip_riposte')),
        ];
      case TowerOath.crows:
        return [
          FightPlateStatus(
              icon: Icons.keyboard_double_arrow_right,
              count: 0,
              color: sign,
              tip: tr(ref, 'tower_oath_tip_momentum'),
              custom: Row(
                  key: const Key('fight_oath_momentum'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.keyboard_double_arrow_right,
                        size: 12, color: sign),
                    for (var i = 0; i < 3; i++)
                      Padding(
                          padding: const EdgeInsets.only(right: 1),
                          child:
                              FightOathSign(sign, filled: i < live.momentum)),
                    if (live.holdsLeft > 0) ...[
                      const SizedBox(width: 3),
                      Icon(Icons.shield_outlined, size: 12, color: sign),
                      Text('${live.holdsLeft}',
                          style: fightPlateText(11,
                              color: sign, weight: FontWeight.w800)),
                    ],
                  ])),
        ];
      default:
        return const [];
    }
  }

  List<FightPlateStatus> _plateStatuses(List<StatusEffect> effects) => [
        for (final s in effects)
          FightPlateStatus(
              icon: switch (s.type) {
                StatusEffectType.poison => Icons.science_outlined,
                StatusEffectType.burn => Icons.local_fire_department,
                StatusEffectType.chill => Icons.ac_unit,
                StatusEffectType.shock => Icons.bolt,
                StatusEffectType.frozen => Icons.severe_cold,
                StatusEffectType.stun => Icons.flash_off,
                StatusEffectType.weaken => Icons.trending_down,
              },
              // Chill and Shock last "until used": their count is the stacks.
              // A Burn's turns are the sky's (a rain storm: one, #1826).
              count: s.type == StatusEffectType.burn
                  ? nextTickFor(effects, s.type, sky: _sky).turnsLeft
                  : s.remainingTurns >= 1000
                      ? s.magnitude
                      : s.remainingTurns,
              color: switch (s.type) {
                StatusEffectType.poison => Colors.lightGreenAccent,
                StatusEffectType.burn => Colors.deepOrangeAccent,
                StatusEffectType.chill => Colors.lightBlueAccent,
                StatusEffectType.shock => Colors.yellowAccent,
                StatusEffectType.frozen => Colors.cyanAccent,
                StatusEffectType.stun => Colors.amberAccent,
                StatusEffectType.weaken => _weakenColour(),
              },
              tip: tr(ref, 'status_${s.type.name}_label'),
              body: fightEffectBody(
                  ref.read(appLanguageProvider),
                  switch (s.type) {
                    StatusEffectType.poison => FightEffect.poison,
                    StatusEffectType.burn => FightEffect.burn,
                    StatusEffectType.chill => FightEffect.chill,
                    StatusEffectType.shock => FightEffect.shock,
                    StatusEffectType.frozen => FightEffect.frozen,
                    StatusEffectType.stun => stunChipOf(s),
                    StatusEffectType.weaken => FightEffect.weaken,
                  },
                  n: s.magnitude,
                  turns: s.remainingTurns >= 1000 ? 0 : s.remainingTurns,
                  tick: s.type == StatusEffectType.burn
                      ? nextTickFor(effects, s.type, sky: _sky)
                      : null)),
      ];

  /// The foes' plates in one row above the group, never touching, and the
  /// hero's above him.
  List<Widget> _simplePlates(
      Size box,
      EdgeInsets pad,
      double dieZone,
      ({bool foe, int index})? aimed,
      int heroBlow,
      _FacePreview? heroPreview,
      Map<String, dynamic> items) {
    final foes = _enemies;
    final hero = _party.firstWhere((m) => m.isPlayer, orElse: () => _party[0]);
    final sc = _sceneScales(box);
    final far = _farOf(box);
    final n = max(1, foes.length);
    final narrow = FightFoePlate.narrowFor(n, box.width);
    // A guardian's plate is a little larger than the others (when the plates
    // still fit side by side).
    final plateW = FightFoePlate.widthFor(n, box.width);
    final guardianExtra = _guardianPlate &&
            n < 3 &&
            box.width - 12 - (n - 1) * 4 - n * plateW >= 12
        ? 12.0
        : 0.0;
    double widthOf(_EnemyMember e) =>
        plateW + (_isGuardianFoe(e) ? guardianExtra : 0);
    final spots = _foeSpots(box);
    // Plates keep their own distance: two plates never touch, however near
    // their foes stand.
    final plateX = [for (final s in spots) s.cx];
    if (plateX.length == 2) {
      final mid = (plateX[0] + plateX[1]) / 2;
      // Half the gap the two widths and 6 dp between them need.
      final half = (widthOf(foes[0]) + widthOf(foes[1])) / 4 + 3;
      plateX[0] = min(plateX[0], mid - half);
      plateX[1] = max(plateX[1], mid + half);
    }
    // Three foes on a short screen: plates keep to the name, the bar and the
    // number (the affixes and the elements are in the sheet).
    final squeezed = foes.length >= 3 && box.height < 700;
    // The middle plate of three stands a row higher; a row with a tag or an
    // affix line is a little taller.
    final midRaise = squeezed
        ? 0.0
        : foes.any((e) => e.affixes.isNotEmpty || _plateTag(e) != null)
            ? 90.0
            : 76.0;
    if (squeezed && plateX.length == 3) {
      // Three plates side by side across the width (113 dp each): none is
      // raised, so none leaves the screen's top, and each keeps its name.
      plateX[0] = 6 + plateW / 2;
      plateX[1] = box.width / 2;
      plateX[2] = box.width - 6 - plateW / 2;
    }
    // Three plates stand in one row over the tallest foe of the group; in a
    // pair each stands over its own (a tall neighbour would push a long name
    // up under the sky's label on a small phone).
    final tallest = foes.length < 3
        ? 54.0
        : foes.map((e) => foeTopPxOf(e.enemyId)).fold(54.0, max);
    final plateBottom = far - tallest * sc.kf - (foes.length >= 3 ? 14 : 0) - 4;
    final heroFeet =
        box.height - pad.bottom - _dieZoneOf(box) - _heroGapOf(box);
    // The foe the hero's die is aimed at: the picked die's target, else the
    // target chosen for him (one foe: always that one).
    final aimOn = _awaitingDecision && !_rolling && !_over;
    // A guard, heal or mana face is for the hero, not for a foe: no foe is
    // aimed and the hero's plate lights instead.
    final heroStrikes = _strikerIds().contains(hero.id);
    final foeAimedKey = (!aimOn || !heroStrikes)
        ? null
        : (_towerAimedFoeKey() ??
            (foes.length == 1 ? foes.first.key : _selectedTargets[hero.id]));
    // Where a plate's bottom edge stands (from the top): over its own foe, below
    // the corner marks and the turn word (a high flyer's plate never leaves
    // the screen).
    double ownLimit(int i, _EnemyMember e) =>
        spots[i].feetY - foeTopPxOf(e.enemyId) * sc.kf - 4;
    double plateTop(int i, _EnemyMember e) =>
        max(min(plateBottom, ownLimit(i, e)), pad.top + 134);
    double lowered(int i, _EnemyMember e) =>
        squeezed ? min(8.0, max(0.0, ownLimit(i, e) - plateTop(i, e))) : 0.0;
    return [
      for (final (i, e) in foes.indexed)
        if (_foeStillShown(e) || (_felledBosses.contains(e.key) && !_winClears))
          Positioned(
              left: (plateX[i] - widthOf(e) / 2)
                  .clamp(0.0, box.width - widthOf(e)),
              width: widthOf(e),
              // Three foes: the middle plate stands a row higher.
              bottom: box.height -
                  plateTop(i, e) +
                  (foes.length >= 3 && i == 1 ? midRaise : 0) -
                  // The short screen's row of three sits a little lower, clear
                  // of the turn word, but never down over its own foe (the
                  // middle one stands further back).
                  lowered(i, e),
              child: KeyedSubtree(
                  key: _plateBoxKeys.putIfAbsent(e.key, GlobalKey.new),
                  child: FightFoePlate(
                      key: Key('enemy_slot_${e.key}'),
                      name:
                          e.plateName.isNotEmpty ? e.plateName : e.displayName,
                      tag: _plateTag(e),
                      guardian: _isGuardianFoe(e) && e.isAlive,
                      affixes: e.affixes.isEmpty || squeezed
                          ? null
                          : e.affixes
                              .map((a) => tr(ref, affixLabelKey(a)))
                              .join(', '),
                      elements: e.isAlive ? _elementMarks(e) : const [],
                      inlineElements: squeezed,
                      rolling: _foePhase,
                      heavy: _plateNext(e).windUp,
                      // A sign with a count: the turns till the heavy blow
                      // lands (1 next turn, 0 now), not a sentence.
                      heavyLabel:
                          e.chargedBlow != null || (e.pendingMove?.release ?? false)
                              ? '0'
                              : '1',
                      hp: _shownHp('e:${e.key}', e.currentHealth),
                      maxHp: e.maxHealth,
                      // The aimed foe loses the blow (a resistance not yet met may
                      // halve it: only the sure loss is told then, "?"); the
                      // others lose their splash (a Cleave on two foes), told the
                      // same way.
                      preview: heroBlow <= 0
                          ? 0
                          : (foes.length == 1 || foeAimedKey == e.key)
                              ? min(heroPreview?.sureDamage ?? heroBlow,
                                  e.currentHealth)
                              : min(
                                  _splashLoss(heroPreview, e), e.currentHealth),
                      unsure:
                          heroBlow > 0 && (heroPreview?.unsureOn(e) ?? false),
                      stopped: e.isAlive && _toldStopped(e),
                      eased: _heritageEased(e),
                      previewMax: heroBlow > 0 && (heroPreview?.unsureOn(e) ?? false)
                          ? min(heroPreview!.shownOn(e), e.currentHealth)
                          : 0,
                      // A blow that surely fells it says KO after the arrow.
                      ko: heroBlow > 0 &&
                          e.isAlive &&
                          ((foes.length == 1 || foeAimedKey == e.key)
                              ? (heroPreview?.lethal ?? false)
                              : _splashFells(heroPreview, e)),
                      // A first climb's floors 1 and 2: an unread blow ("?") is not
                      // shown yet (a big hit always is), as on today's page.
                      next: _simpleNewcomer && _plateNext(e).icon == Icons.help_outline
                          ? null
                          : _plateNext(e),
                      statuses: [
                        ..._oathFoeMarks(
                            _plateStatuses(_goblinMarksHeld.contains(e.key)
                                ? [
                                    for (final s in e.statusEffects)
                                      if (!const {
                                        StatusEffectType.poison,
                                        StatusEffectType.weaken,
                                        StatusEffectType.stun,
                                      }.contains(s.type))
                                        s
                                  ]
                                : e.statusEffects)),
                        ..._heritageFoeMarks(e),
                      ],
                      guard: e.guard,
                      guardTip: tr(ref, 'effect_block_label'),
                      aimed: foeAimedKey == e.key,
                      dead: !e.isAlive,
                      narrow: narrow,
                      onNextTap: () => foes.length >= 2 &&
                              _awaitingDecision &&
                              !_rolling &&
                              !_over &&
                              e.isAlive
                          ? _simpleTapFoe(i)
                          : _nextBlowLine(e),
                      // A tap aims while a strike waits (two foes or more),
                      // else shows what acts on it now (562); a long press
                      // opens its whole sheet, as before.
                      onTap: () => foes.length >= 2 &&
                              _awaitingDecision &&
                              !_rolling &&
                              !_over &&
                              e.isAlive
                          ? _simpleTapFoe(i)
                          : _openFoeEffects(e),
                      onLongPress: () => _showEnemySheet(e)))),
      Positioned(
          // To the right of the hero at his shoulders, below the cut.
          left: box.width * .22 +
              (_nativeHero()?.halfWidth ??
                      heroHalfWidthPx(heroIdsOf(context).race,
                          heroIdsOf(context).calling)) *
                  sc.k +
              4,
          width: FightFoePlate.normalWidth,
          // Never lower than his feet: a small hero's foes stand nearer his
          // feet, and 70 under theirs would sink the plate into the strip.
          bottom:
              box.height - min(max(heroFeet - 18 * sc.k, far + 70), heroFeet),
          child: DecoratedBox(
              decoration: BoxDecoration(
                  color: fxBacking, borderRadius: BorderRadius.circular(4)),
              child: FightHeroPlate(
                  key: Key('party_slot_${hero.id}'),
                  // A won fight's debt paid back: the health shown
                  // coming back (the plate's "+3", 2.10.566).
                  hp: _shownHp('m:${hero.id}', hero.currentHealth) -
                      (_over ? _heritageDebtBack : 0),
                  maxHp: hero.maxHealth,
                  // The forecast drops the blow of a lone foe the strike kills.
                  // What the foes will take from him, and what his own face
                  // costs him (the voidkin's borrowing, a promise broken:
                  // 2.10.566), even when his blow ends the fight.
                  incoming: (foes.length == 1 &&
                              heroBlow > 0 &&
                              (heroPreview?.lethal ?? false)
                          ? 0
                          : _heroLossTold(hero, items)) +
                      (heroPreview?.selfCost ?? 0),
                  tick: _heroTickStatus(hero, items),
                  // The armour meter where the fight plays it (full at the
                  // opening, drained by blows, raised by Brace, Shoulder In,
                  // Ram), else the flat armour.
                  armour: _armourMeterOn
                      ? hero.armourMeter
                      : hero.armor +
                          equipmentBonusFor(
                              hero.equippedItemIds, items, 'armor'),
                  armourMax: _armourMeterOn
                      ? max(hero.armourOpening, hero.armourMeter)
                      : 0,
                  armourAfter: _armourMeterOn
                      ? _incomingBreakdown(hero, items).meterAfter
                      : -1,
                  armourTip: tr(ref, 'armor_label'),
                  block: hero.block,
                  blockTip: tr(ref, 'effect_block_label'),
                  gain: _over && _heritageDebtBack > 0
                      ? _heritageDebtBack
                      : aimOn && !heroStrikes
                          ? (heroPreview?.healing ?? 0)
                          : 0,
                  statuses: [
                    ..._plateStatuses(_goblinMarksHeld.contains('hero')
                        ? [
                            for (final s in hero.statusEffects)
                              if (s.type != StatusEffectType.poison) s
                          ]
                        : hero.statusEffects),
                    ..._oathHeroMarks(),
                    ..._heritageHeroMarks(),
                  ],
                  // A voidkin's debt, in the bar's empty part (2.10.566).
                  eased: _heritageHeroEased,
                  debt: _heritageDebtShown(
                      _shownHp('m:${hero.id}', hero.currentHealth),
                      hero.currentHealth),
                  picked: aimOn && !heroStrikes,
                  healed: aimed != null && !aimed.foe && aimed.index == 0,
                  // A tap: what acts on him now (562); a long press: his
                  // whole sheet, as before.
                  onTap: () => _openHeroEffects(hero, items),
                  onLongPress: () => _openHeroSheet(hero, items)))),
    ];
  }

  /// Where each foe stands: the plate's limits give the spread (one in the
  /// middle, two apart, three over the width with the middle one further
  /// back); a flyer or a low foe takes its own place (fight_foe_places.dart).
  List<
      ({
        String look,
        FoeStance stance,
        double cx,
        double feetY,
        double floorY
      })> _foeSpots(Size box) {
    final foes = _enemies;
    final kf = _sceneScales(box).kf;
    final floorLine = farFloorOf(_plateHere());
    final span = floorLine.right - floorLine.left;
    final xs = switch (foes.length) {
      1 => [floorLine.left + span * .5],
      2 => [floorLine.left + span * .22, floorLine.left + span * .78],
      _ => floorLine.three ??
          [
            floorLine.left - span * .06,
            floorLine.left + span * .5,
            floorLine.left + span * 1.06,
          ],
    };
    final far = _farOf(box);
    return [
      for (final (i, e) in foes.indexed)
        () {
          final stance = foeStanceOf(bossSouthAsset(e.enemyId) ??
              _frontAssetOf(e.enemyId) ??
              enemyFightSprite(e.enemyId)?.idleAsset ??
              e.enemyId);
          final base = xs[min(i, xs.length - 1)] * box.width;
          final floorY = far + (foes.length >= 3 && i == 1 ? -14.0 : 0);
          final spot = foeSpotOf(stance,
              cx: base,
              feetY: floorY,
              figureH: 48 * kf,
              figureW: 44 * kf,
              floorWidth: span * box.width,
              floorLeft: floorLine.left * box.width,
              pageWidth: box.width);
          // In a group a grounded foe never leaves its spot (no overlap, and
          // the plate stays over it); only a flyer rises clear of the row.
          final grounded = foes.indexed.any((g) =>
              g.$1 != i &&
              foeStanceOf(bossSouthAsset(g.$2.enemyId) ??
                      _frontAssetOf(g.$2.enemyId) ??
                      enemyFightSprite(g.$2.enemyId)?.idleAsset ??
                      g.$2.enemyId) !=
                  FoeStance.winged);
          final crowded = stance != FoeStance.winged &&
              [
                for (var j = 0; j < foes.length; j++)
                  if (j != i) xs[min(j, xs.length - 1)] * box.width
              ].any((x) => (x - spot.cx).abs() < 52 * kf);
          final tallest =
              foes.map((f) => foeTopPxOf(f.enemyId)).fold(54.0, max);
          final rowTop =
              far - tallest * kf - (foes.length >= 3 ? 14 : 0) - 4 - 76 - 6;
          return (
            look: e.enemyId,
            stance: stance,
            cx: crowded ? base : spot.cx,
            // A flyer rises clear of the plate row, but never so high that
            // its plate (kept below the corner marks) would cover it.
            feetY: max(
                stance == FoeStance.winged && grounded
                    ? min(spot.feetY, rowTop)
                    : spot.feetY,
                stance == FoeStance.winged
                    ? MediaQuery.paddingOf(context).top +
                        134 +
                        foeTopPxOf(e.enemyId) * kf +
                        4
                    : 0.0),
            floorY: floorY
          );
        }(),
    ];
  }

  /// A tap on a foe's next-blow tile: one line, what the icon means and the
  /// move's name when the party can read it.
  void _nextBlowLine(_EnemyMember e) {
    final pending = e.pendingMove;
    final String text;
    final IconData icon = _foeIntentMark(e).icon;
    if (e.staggered) {
      text = tr(ref, 'intent_staggered_label');
    } else if ((pending != null && pending.release) || e.chargedBlow != null) {
      text = tr(ref, 'intent_charged_label');
    } else if (pending == null ||
        e.pendingSpent ||
        _shownTierFor(e, read: widget.modifiers.foeDiceRead) ==
            TelegraphTier.none) {
      // The Tower says why its "?" hides the move (fog, ambush, dark).
      final why = widget.modifiers.tower && towerMovesAlwaysTold
          ? _hiddenWhyKey(e)
          : null;
      text = tr(ref, why ?? 'simple_cannot_read');
    } else {
      final skills = ref.read(localizedDbProvider(skillsSchema)).value;
      final skill = skills?[pending.move.skillId];
      final name = skill is Map ? skill['name'] as String? : null;
      final kind = tr(ref, foeCategoryKey(categoryFor(pending.move)));
      final seen = widget.modifiers.tower && towerMovesAlwaysTold
          ? _seenThroughKey(e)
          : null;
      text = '${name == null || name.isEmpty ? kind : '$name \u2014 $kind'}'
          '${seen == null ? '' : ' ${tr(ref, seen)}'}';
    }
    _fightNotice(context, icon: icon, message: text);
  }

  /// A tap on a foe (its figure or its plate) aims the die outright, with no
  /// tap on the die first: the picked die, else the hero's. Before a throw
  /// it opens the foe's sheet; a long press always does.
  void _simpleTapFoe(int i) {
    if (i >= _enemies.length) return;
    final e = _enemies[i];
    ref.read(aimHintSeenProvider.notifier).setEnabled(true);
    if (_awaitingDecision && !_rolling && !_over && e.isAlive) {
      final hero =
          _party.firstWhere((m) => m.isPlayer, orElse: () => _party[0]);
      _towerAim(_dieLocks.selected ?? hero.id, true, i);
    } else {
      _showEnemySheet(e);
    }
  }

  /// What the ground did and what struck the party, as one small block of
  /// at most two lines, the ground's line first; null when there is nothing
  /// to say. Shared with the giants' page (which places it itself).
  Widget? _struckBlock(TextStyle Function(double, {Color c}) ts,
      {bool onStrip = false, double width = 120}) {
    final notes = [..._notesNow(), ..._foeNotesNow()];
    if (_strikes.isEmpty && notes.isEmpty) return null;
    final lines = [
      ...notes,
      if (_strikes.isNotEmpty)
        ..._strikeLines(compact: notes.isNotEmpty, split: onStrip),
    ];
    final block = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            onStrip ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          for (final (i, l) in lines.indexed)
            Text(l,
                key: Key('simple_struck_line_$i'),
                maxLines: onStrip ? 2 : 1,
                softWrap: onStrip,
                textAlign: onStrip ? TextAlign.left : TextAlign.center,
                style: ts(onStrip ? 11 : 12)),
        ]);
    return DecoratedBox(
        decoration: BoxDecoration(
            color: fxBacking, borderRadius: BorderRadius.circular(4)),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            child: onStrip
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: SizedBox(width: width - 12, child: block))
                : block));
  }

  /// The parts of a strike's number, one line each, none at 0, the total
  /// last: "Face 4 / You 6 / Gear 2 / Foe's weakness +21 / = 33".
  String _partsLines(StrikeParts p) {
    String signed(int n) => n > 0 ? '+$n' : '\u2212${n.abs()}';
    final rows = <String>[
      if (p.face != 0)
        '${tr(ref, p.skillFace ? 'simple_part_skill' : 'simple_part_face')} '
            '${p.face}',
      if (p.rank != 0) '${tr(ref, 'simple_part_you')} ${p.rank}',
      if (p.gear != 0) '${tr(ref, 'simple_part_gear')} ${p.gear}',
      if (p.bonuses != 0)
        '${tr(ref, 'simple_part_bonuses')} ${signed(p.bonuses)}',
      if (p.calling != 0)
        '${tr(ref, 'simple_part_calling')} ${signed(p.calling)}',
      if (p.foe != 0)
        '${tr(ref, p.foe > 0 ? 'simple_part_weak' : 'simple_part_armour')} '
            '${signed(p.foe)}',
      '= ${p.total}',
    ];
    return rows.join('\n');
  }

  /// The mana's own word: the Drawer's is ink.
  String _manaWord() => ref.read(playerSessionProvider).professionId == 'mage'
      ? tr(ref, 'face_kind_mana_mage')
      : tr(ref, 'face_kind_mana');

  /// What the picked die will do, in a line of its own at a readable size,
  /// its number never cut (it scales down whole); a tap opens the sum. Null
  /// until a throw waits. Shared with the giants' page.
  Widget? _wordLine(List<_PartyMember> acting, _FacePreview? preview,
      int heroBlow, TextStyle Function(double, {Color c}) ts) {
    final line = _wordLineRaw(acting, preview, heroBlow, ts);
    if (line == null) return null;
    // A raised sheet stands over it: no sliver of it shows below the panel.
    return ValueListenableBuilder<bool>(
        valueListenable: fightRingWordsHidden,
        builder: (_, hidden, __) =>
            Opacity(opacity: hidden ? 0 : 1, child: line));
  }

  Widget? _wordLineRaw(List<_PartyMember> acting, _FacePreview? preview,
      int heroBlow, TextStyle Function(double, {Color c}) ts) {
    if (acting.length != 1 || !(_awaitingDecision || _rolling) || _rolling) {
      return null;
    }
    final word = _outcomeWord(acting.first, preview, heroBlow);
    if (word == null) return null;
    // A face that does several things says each by its sign and its number
    // ("mana +1 \u00b7 shield +4"), no words.
    final bits = _outcomeBits(acting.first, preview, heroBlow);
    if (bits.length > 1) {
      IconData icon(String k) => switch (k) {
            'heal' => Icons.favorite,
            'guard' => Icons.shield_outlined,
            'mana' => manaIcon,
            _ => Icons.bolt,
          };
      return FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
              key: const Key('simple_strike_word'),
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, b) in bits.indexed) ...[
                  if (i > 0) Text(' \u00b7 ', style: ts(17)),
                  Icon(icon(b.kind), size: IconSize.s16, color: fxPaper),
                  Text(
                      ' ${b.kind == 'hit' || b.kind == 'heavy' ? '' : '+'}${b.n}',
                      style: ts(17)),
                ],
              ]));
    }
    // No sum for a face that deals nothing (its words say what it gives).
    final parts = (preview?.parts?.total ?? 0) > 0 ? preview?.parts : null;
    return GestureDetector(
        key: const Key('simple_strike_word_tap'),
        behavior: HitTestBehavior.opaque,
        onTap: parts == null
            ? null
            : () => _fightNotice(context,
                icon: Icons.calculate_outlined,
                message: _partsLines(parts),
                duration: const Duration(milliseconds: 4200)),
        child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(word,
                key: const Key('simple_strike_word'), style: ts(17))));
  }

  /// What the foes' turn did in words (a guard, a broken wind-up, a burn
  /// biting), in one line of this round.
  List<String> _foeNotesNow() {
    final now = [
      for (final n in _foeNotes)
        if (n.round == _roundsStarted) n.text
    ];
    return now.isEmpty ? const [] : [now.join(' \u00b7 ')];
  }

  /// What the ground did as this round opened, in one line:
  /// "Wellspring: Caged Flame +5, You +2" (several foes in one total).
  List<String> _notesNow() {
    final now = [
      for (final n in _notes)
        if (n.round == _roundsStarted) n
    ];
    if (now.isEmpty) return const [];
    String sign(bool mend, int n) => '${mend ? '+' : '\u2212'}$n';
    final foes = now.where((n) => n.foe).toList();
    final party = now.where((n) => !n.foe).toList();
    final parts = <String>[
      if (foes.length == 1)
        '${_enemies.length > 1 ? '${foes.first.who} ' : ''}'
            '${sign(foes.first.mend, foes.first.change)}'
      else if (foes.length > 1)
        '${tr(ref, 'simple_struck_many').replaceAll('{n}', '${foes.length}')} '
            '${sign(foes.first.mend, foes.fold(0, (a, n) => a + n.change))}',
      for (final n in party)
        '${n.you ? tr(ref, 'you_label') : n.who} ${sign(n.mend, n.change)}',
    ];
    return [
      '${now.first.name}${ref.read(appLanguageProvider) == AppLanguage.fr ? '\u00A0' : ''}: ${parts.join(', ')}'
    ];
  }

  /// What struck the party since the last roll, one short line a foe (two at
  /// most; three or more foes in one total): "Jaguar: 7, blocked 3".
  List<String> _strikeLines({bool compact = false, bool split = false}) {
    // Only the last foes' turn: an older round's blows are not shown again.
    final last = _strikes.last.round;
    final strikes = _strikes.where((s) => s.round == last).toList();
    String one(
        ({
          String name,
          int dealt,
          int stopped,
          bool dodged,
          bool crit,
          bool heavy,
          int round
        }) s,
        {bool named = true}) {
      // "You dodged Bandit" stands whole, with no name before it.
      if (s.dodged) {
        return tr(ref, 'simple_struck_dodged').replaceAll('{name}', s.name);
      }
      final parts = <String>[
        if (s.dodged)
          ''
        else ...[
          s.heavy
              ? '${tr(ref, 'simple_struck_heavy')} ${s.dealt}'
              : '${s.dealt}',
          if (s.crit) tr(ref, 'simple_struck_crit'),
          if (s.stopped > 0)
            tr(ref, 'simple_struck_blocked').replaceAll('{n}', '${s.stopped}'),
        ],
      ];
      // With one foe the name gives way to the word "Blow" ("Blow: 5").
      return named && _enemies.length > 1
          ? '${s.name}: ${parts.join(', ')}'
          : s.heavy
              ? parts.join(', ')
              : '${tr(ref, 'simple_struck_blow')}'
                  '${ref.read(appLanguageProvider) == AppLanguage.fr ? '\u00a0: ' : ': '}'
                  '${parts.join(', ')}';
    }

    // Two lines at most with the ground's line above: blows in one total.
    if (strikes.length <= (compact ? 1 : 2)) {
      return [for (final s in strikes) one(s)];
    }
    final dealt = strikes.fold(0, (a, s) => a + s.dealt);
    final stopped = strikes.fold(0, (a, s) => a + s.stopped);
    // The two hardest blows named, then the total (when there is room).
    final hardest = [...strikes]..sort((a, b) => b.dealt.compareTo(a.dealt));
    final top2 = hardest.take(2).where((s) => s.dealt > 0).toList();
    // In the narrow cell by the die each foe has its line (a long name wraps
    // by itself, never leaving a dot hanging).
    final named2 = compact || split
        ? null
        : top2.map((s) => '${s.name} ${s.dealt}').join(' \u00b7 ');
    return [
      if (split && !compact)
        for (final s in top2) '${s.name} ${s.dealt}',
      if (named2 != null && named2.isNotEmpty) named2,
      '${tr(ref, 'simple_struck_many').replaceAll('{n}', '${strikes.length}')}'
          '${ref.read(appLanguageProvider) == AppLanguage.fr ? '\u00A0' : ''}: '
          '$dealt${stopped > 0 ? ', ${tr(ref, 'simple_struck_blocked').replaceAll('{n}', '$stopped')}' : ''}'
    ];
  }

  /// Whether the page may say its one-time how-to lines: always in the story;
  /// in the Tower, not once its tutorial was skipped.
  bool get _teaches =>
      !widget.modifiers.tower || ref.watch(towerLessonsProvider);

  /// Starts the clock that marks the hurry hint as seen (a few seconds after
  /// it first shows); true so it can sit in a condition.
  bool _armHurryHint() {
    void seen() {
      if (mounted) ref.read(hurryHintSeenProvider.notifier).setEnabled(true);
    }

    // Seen at the player's next tap (2.10.551: no timed notice; the tap
    // hurries the foes as the hint says), four seconds in the tests.
    if (_hurryHintTimer == null && _hurryHintUntap == null) {
      if (noticeStay(const Duration(seconds: 4)) case final s?) {
        _hurryHintTimer = Timer(s, seen);
      } else {
        _hurryHintUntap = onNextTap(seen);
      }
    }
    return true;
  }

  /// Whether a foe is still drawn: a living one, and a fallen one only until
  /// the blow that felled it has played (a short while), never again at a
  /// later effect.
  bool _foeStillShown(_EnemyMember e) {
    if (e.isAlive) {
      _fellAt.remove(e.key);
      return true;
    }
    // The Tower's win clears the field before its loot comes.
    if (_winClears) return false;
    final at = _fellAt.putIfAbsent(e.key, DateTime.now);
    return _vfx.busy &&
        DateTime.now().difference(at) < const Duration(milliseconds: 1600);
  }

  /// The gauge's rule, in a few words: what the calling's meter does (the
  /// Edge, the Fire, the Aim), not the list of first strokes.
  String _gaugeRuleText(String calling, String labelKey) {
    final hint = switch (calling) {
      'rogue' => tr(ref, 'edge_ready'),
      'cleric' => tr(ref, 'fire_hint'),
      _ =>
        '${tr(ref, 'aim_called_shot')} \u00b7 ${tr(ref, 'aim_scatter_warn')}',
    };
    return '${tr(ref, labelKey)}: $hint';
  }

  void _gaugeRule(String calling, String labelKey) {
    _fightNotice(context,
        icon: switch (calling) {
          'rogue' => Icons.flash_on,
          'cleric' => Icons.local_fire_department,
          _ => Icons.gps_fixed,
        },
        message: _gaugeRuleText(calling, labelKey),
        duration: const Duration(milliseconds: 4200));
  }

  /// The potion's first tap says what it is and gives; the second drinks.
  void _simplePotionTap() {
    _potionArm?.cancel();
    _potionUntap?.call();
    _potionUntap = null;
    if (_potionArmed) {
      _update(() => _potionArmed = false);
      _usePotion();
      return;
    }
    _update(() => _potionArmed = true);
    void disarm() {
      if (mounted && _potionArmed) _update(() => _potionArmed = false);
    }

    // It stays armed until the next tap (2.10.551, the user: nothing timed):
    // on the potion it drinks, anywhere else it lets go. Five seconds in the
    // tests.
    if (noticeStay(const Duration(seconds: 5)) case final s?) {
      _potionArm = Timer(s, disarm);
    } else {
      _potionUntap = afterNextTap(disarm);
    }
  }

  /// "Floor 12" for a Tower climb, "Depth 3" in the Descent, null elsewhere.
  String? _floorWord() {
    final run = ref.read(towerProvider).value?.run;
    if (!widget.modifiers.tower || run == null) return null;
    return run.isDescent
        ? tr(ref, 'descent_recap_floor').replaceAll('{floor}', '${run.floor}')
        : tr(ref, 'tower_arrival_floor').replaceAll('{n}', '${run.floor}');
  }

  /// The gold word before a plate's name: a foe that ran, one frozen solid,
  /// an elite (in that order: the passing state first).
  String? _plateTag(_EnemyMember e) {
    if (e.fled) return tr(ref, 'foe_fled_tag');
    if (e.statusEffects.any((x) => x.type == StatusEffectType.frozen)) {
      return tr(ref, 'frost_frozen');
    }
    if (_isElite && e.isAlive) return tr(ref, 'elite_prefix');
    // A boss is Boss, a warden Gardien (2.10.541, one word per foe on the
    // flag, here and on the end page).
    if (_isGuardianFoe(e) && e.isAlive) {
      return tr(
          ref, _guardianIsBoss ? 'tower_banner_boss' : 'tower_banner_warden');
    }
    return null;
  }

  /// The guardian of a guardian's fight: its first foe (a companion beside it
  /// is an ordinary foe).
  bool _isGuardianFoe(_EnemyMember e) =>
      _guardianPlate && _enemies.isNotEmpty && e.key == _enemies.first.key;

  /// The guardian of this fight is a boss (a Descent's depths 12 and 24,
  /// which fight as the Tower's boss floors), not a warden.
  bool get _guardianIsBoss {
    final run = ref.read(towerProvider).value?.run;
    final floor = FightPlateOverride.maybeOf(context)?.floor ?? run?.floor;
    if (floor == null) return false;
    return TowerLadder.isBoss(
        run?.isDescent ?? false ? descentStandInFloor(floor) : floor);
  }

  /// A guardian's fight (a warden floor of the Tower, a guardian depth of the
  /// Descent) on the ordinary page: not a giant (its own page), not an Elite.
  bool get _guardianPlate {
    if (!widget.modifiers.tower || _isElite || _colossus != null) return false;
    final run = ref.read(towerProvider).value?.run;
    final floor = FightPlateOverride.maybeOf(context)?.floor ?? run?.floor;
    if (floor == null) return false;
    return run?.isDescent ?? false
        ? floor > 1 && descentGuardians.containsKey(floor)
        : TowerLadder.isWarden(floor);
  }

  /// Whether [e]'s plate says "HEAVY next turn": it is about to wind up, and
  /// the party reads it or is in the Tower.
  bool _tellsWindUpNext(_EnemyMember e) {
    final pending = e.pendingMove;
    return e.isAlive &&
        !e.staggered &&
        !isStunned(e.statusEffects) &&
        pending != null &&
        !e.pendingSpent &&
        !pending.release &&
        categoryFor(pending.move) == MoveCategory.charge &&
        // In the Tower whatever the party's read ([_foeWindingUp]).
        (_foeWindingUp(e) ||
            _effectiveTierFor(e, read: widget.modifiers.foeDiceRead) !=
                TelegraphTier.none);
  }

  FightNextBlow _plateNext(_EnemyMember e) {
    final m = _foeIntentMark(e);
    // A foe about to wind up shows it a turn ahead ("HEAVY next turn") with
    // the blow it will release.
    if (!m.orange && _tellsWindUpNext(e)) {
      return (
        icon: Icons.hourglass_top,
        text: switch (_toldBlowRaw(e)) { final n? => '$n', _ => null },
        windUp: true
      );
    }
    // An unreadable blow is one "?" (the icon), never two.
    return (
      icon: m.icon,
      text: m.icon == Icons.help_outline ? null : m.text,
      windUp: m.orange
    );
  }

  /// The die strip's height: the buttons need 48 dp, the die 56 at least.
  double _dieZoneOf(Size box) => simpleDieZoneOf(box.height, step: _stepNow);

  /// The scene's size step on this screen (none below 2 device px per dp).
  int get _stepNow => simpleStepFor(MediaQuery.devicePixelRatioOf(context));

  /// How far above the dice zone the hero's feet stand: a larger phone's
  /// taller zone (room for the word line) takes it from here, so he keeps
  /// his distance from the foes.
  double _heroGapOf(Size box) => box.height < 700 ? 14.0 : 10.0;

  /// The rows of sky cropped off the plate on a short screen.
  double _cropOf(Size box) => box.height < 700 ? 118.0 : 0.0;

  /// The foes' feet line on this screen: inside the floor, not on its far
  /// edge (the user's note of 2 January 2027: on the new plates they stood on
  /// the line where the floor meets the wall, as if pasted on it).
  double _farOf(Size box) => _groundOf(box).feet;

  /// Where the plate's far floor line (the wall's foot) lies on this screen,
  /// and where the foes' feet stand: [simpleStandOf] of the way from that
  /// line towards the hero's feet.
  ({double wall, double feet}) _groundOf(Size box) {
    final crop = _cropOf(box);
    final plate = _plateHere();
    final line = -crop +
        (box.height + crop) * farFloorOf(plate).y -
        simpleFoeLiftOf(box.height) -
        _stepRoom[_stepNow];
    final heroFeet = box.height -
        MediaQuery.paddingOf(context).bottom -
        _dieZoneOf(box) -
        _heroGapOf(box);
    // The foes' feet never stand lower than the hero's head + 16 (the hero's
    // plate stands 70 under them, and on a short screen would go behind the
    // die strip).
    final head = heroFeet - 44 * _sceneScales(box).k + 16;
    final f = simpleStandOf(plate);
    // A short phone moves the feet half the way down, the floor line going up
    // for the rest: the hero's effects panel, which rises from the strip,
    // must leave the foes' feet in sight.
    final down = box.height < 700 ? f / 2 : f;
    final feet = min(line + down * (heroFeet - line), head);
    // Held up by the hero's head on a short screen: the floor line goes up
    // instead (a fitted plate only: a covering one keeps its place), so the
    // feet still stand inside the floor.
    final wall = min(line, feet - f / (1 - f) * (heroFeet - feet));
    return (wall: wall, feet: feet);
  }

  /// Whole device pixels per image pixel: the hero 0.8 and the foes 0.6 of
  /// version C4's three.
  ({double k, double kf}) _sceneScales(Size box) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    double snap(double v) => max(1, (v * dpr).round()) / dpr;
    // A short screen draws the hero a little smaller: the foes keep their
    // distance from his head.
    final heroK = simpleHeroPxOf(box.height);
    return (
      k: snap(heroK * simpleSceneScale * _heroStepFactor[_stepNow]),
      kf: snap(1.8 * simpleSceneScale * _foeStepFactor[_stepNow])
    );
  }

  /// In the die's place while the player loses the round, stunned or frozen
  /// with nobody else to roll: what happened (#1842). Nothing otherwise.
  Widget _roundLostLine(TextStyle Function(double, {Color c}) ts) {
    final word = _roundLostWord;
    if (word == null || _over) return const SizedBox.shrink();
    return Center(
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('${tr(ref, word)} ${tr(ref, 'fight_round_lost')}',
                key: const Key('fight_round_lost'),
                textAlign: TextAlign.center,
                style: ts(14, c: fxPaper).copyWith(shadows: gaugeOutline))));
  }

  /// The die strip: the die in the middle with the written buttons round it
  /// (Reroll, Confirm, Roll: FightDieRow), the swipe up and the screen-reader
  /// action that confirm the throw, and what the die will do.
  Widget _buildSimpleDice(
    List<_PartyMember> acting,
    Map<String, dynamic> dice,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    bool canLock,
    bool anyDie,
    int rollsLeft,
    bool allLocked,
    _FacePreview? preview,
    int heroBlow,
    TextStyle Function(double, {Color c}) ts,
    bool tight,
  ) {
    if (acting.isEmpty) return _roundLostLine(ts);
    final rolled = _awaitingDecision || _rolling;
    final foesTurn = _foePhase || _foeTurn || _foesBusy;
    final dieSize =
        simpleDieSizeOf((_pageBox ?? MediaQuery.sizeOf(context)).height);
    final cube = dieSize - 20;
    final canConfirm =
        _awaitingDecision && !_rolling && !_foesBusy && _allTargetsPicked;
    final shown = _previewShown(skills, items, ref.read(appLanguageProvider));
    // Every die takes the same footprint whatever its shape or class.
    Widget norm(Widget tile, double c) => SizedBox(
        width: c + 8,
        height: c + 8,
        child: FittedBox(fit: BoxFit.contain, child: tile));
    final Widget die = rolled
        ? FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final a in acting)
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: norm(
                        _buildDieTile(
                            a, dice, skills, items, canLock, shown[a.id],
                            cube: acting.length > 1 ? cube * .7 : cube,
                            hideName: true),
                        acting.length > 1 ? cube * .7 : cube)),
            ]))
        : _withSwapMark(
            norm(
                _buildDieTile(acting.first, dice, skills, items, false, preview,
                    cube: cube, hideName: true),
                cube),
            dieSize);
    final dieZoneWidget = Semantics(
        // The swipe's twin for a screen reader or a hand that cannot swipe.
        customSemanticsActions: {
          if (canConfirm)
            CustomSemanticsAction(label: tr(ref, 'confirm_roll_button')): () =>
                _confirmRoll(skills, items),
        },
        container: false,
        child: GestureDetector(
            key: const Key('colossus_dice_zone'),
            behavior: HitTestBehavior.translucent,
            onVerticalDragEnd: (d) {
              if ((d.primaryVelocity ?? 0) < -250 &&
                  canConfirm &&
                  !_justHurried) {
                _confirmRoll(skills, items);
              }
            },
            child: Stack(alignment: Alignment.topCenter, children: [
              Opacity(
                  opacity: foesTurn ? .6 : 1,
                  child: FightDieRow(
                      die: die,
                      dieSize: dieSize,
                      deciding: rolled,
                      rerollLabel: '${tr(ref, 'reroll_button')} ($rollsLeft)',
                      rollIcon: _heritageRollIcon(),
                      onGreyTap: _greyRowTap,
                      confirmLabel: tr(ref, 'confirm_roll_button'),
                      rollLabel: tr(ref, 'roll_dice_button'),
                      underRoll: _directQuickLine(dice, skills, items),
                      onReroll:
                          (_rolling || foesTurn || rollsLeft <= 0 || allLocked)
                              ? null
                              : () => _rollDice(dice, skills, items),
                      onConfirm: (_rolling || _foesBusy || !_allTargetsPicked)
                          ? null
                          : () {
                              // A press that hurried the foes' turn never
                              // carries on to this button (0.45 s).
                              if (_justHurried) return;
                              _confirmRoll(skills, items);
                            },
                      onRoll: (!anyDie ||
                              _over ||
                              _rolling ||
                              _settlingRound ||
                              _landing ||
                              _foePhase ||
                              _foeTurn)
                          ? null
                          : () {
                              if (_justHurried) return;
                              _strikes.clear();
                              _rollDice(dice, skills, items);
                            })),
            ])));
    return Column(children: [
      Expanded(
          child: Align(
              alignment: Alignment.bottomCenter,
              // The die's row is as tall as the die: the gauge above it never
              // meets it, however short the strip.
              child: SizedBox(height: dieSize, child: dieZoneWidget))),
      SizedBox(height: 20, child: _wordLine(acting, preview, heroBlow, ts)),
    ]);
  }

  /// The strip's height: the gauge line (28) and the button row (48).

  /// One frame for every calling. The warrior's Fury is the model (its meter,
  /// then its arts); the others get a gauge as big as it, their mana beside
  /// it, and their buttons (Spells, the starters' (i)) in one row.
  ({Widget top, Widget? buttons}) _buildSimpleStrip(
      PlayerSession session,
      Map<String, dynamic> skills,
      Map<String, dynamic> items,
      TextStyle Function(double, {Color c}) ts) {
    if (_carver) {
      return (
        top: SizedBox(
            key: _manaRowKey,
            height: 40,
            // At the strip's top: the die row below never meets it.
            child: Align(
                alignment: Alignment.topLeft,
                // A tap on the meter says the Fury's rule.
                child: GestureDetector(
                    key: const Key('simple_fury_tap'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _fightNotice(context,
                        icon: Icons.local_fire_department,
                        message: tr(
                            ref,
                            widget.modifiers.tower
                                ? 'fury_tip_tower'
                                : 'fury_tip'),
                        duration: const Duration(milliseconds: 4200)),
                    child: DefaultTextStyle.merge(
                        style: const TextStyle(shadows: gaugeOutline),
                        child: _buildFuryRow(part: 'meter'))))),
        buttons: SizedBox(height: 44, child: _buildFuryRow(part: 'arts')),
      );
    }
    final known = <SpellSpec>[
      for (final id in _drawerKnownSpellIds(session))
        if (_spells[id] != null) _spells[id]!,
    ];
    Widget gauge(String title, ValueNotifier<int> tick, int Function() count,
        int top, Color color, String core, String infoTitleKey,
        {String? Function()? note}) {
      return ValueListenableBuilder<int>(
        valueListenable: tick,
        builder: (context, _, __) {
          final gaugeRow = FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(children: [
                Text(title.toUpperCase(),
                    style: ts(13, c: color).copyWith(shadows: gaugeOutline)),
                const SizedBox(width: 6),
                // A tall gauge (the cleric's Fire) is a number, not a row of
                // tiny pips.
                if (top > 8)
                  Text('${count()}/$top',
                      style: ts(13, c: fxPaper).copyWith(shadows: gaugeOutline))
                else
                  for (var i = 0; i < top; i++)
                    Padding(
                        padding: const EdgeInsets.only(right: 2),
                        child: Icon(
                            i < count()
                                ? Icons.diamond
                                : Icons.diamond_outlined,
                            size: 12,
                            color: i < count()
                                ? color
                                : fxPaper.withValues(alpha: .22))),
              ]));
          // The note (what the face on the table does with a full bar, or the
          // warning that the next strike scatters it) never shrinks the
          // gauge: it takes the room left, on up to two lines.
          final noteText = note?.call();
          return LayoutBuilder(
              builder: (context, cons) =>
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    ConstrainedBox(
                        constraints: BoxConstraints(
                            maxWidth: cons.maxWidth.isFinite
                                ? cons.maxWidth *
                                    (noteText == null ? 1.0 : 0.72)
                                : double.infinity),
                        child: gaugeRow),
                    if (noteText != null) ...[
                      const SizedBox(width: 6),
                      Flexible(
                          child: Text(noteText,
                              key: const Key('simple_gauge_note'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: ts(11, c: color).copyWith(height: 1.1))),
                    ],
                  ]));
        },
      );
    }

    Widget? line1;
    String? core;
    if (_inker) {
      core = 'rogue';
      line1 = gauge(tr(ref, 'edge_label'), _inkerTick, () => _inkerEdge,
          inkerEdgeTop, Palette.edgeSteel, 'rogue', 'edge_label');
    } else if (_kindler) {
      core = 'cleric';
      line1 = gauge(
          tr(ref, 'fire_label'),
          _kindlerTick,
          () => _core.fire.clamp(0, _fireApi?.cap() ?? 0),
          _fireApi?.cap() ?? 5,
          Palette.flame.shade900,
          'cleric',
          'fire_label');
    } else if (_tracker) {
      core = 'ranger';
      line1 = gauge(tr(ref, 'aim_label'), _trackerTick, () => _trackerAim,
          trackerAimTop, Palette.aimGreen, 'ranger', 'aim_label',
          note: () => (_aimApi?.nextScatters() ?? false)
              ? tr(ref, 'aim_scatter_warn')
              : _trackerShotOnTable()
                  ? tr(ref, 'aim_called_shot')
                  : null);
    }
    // An Inker's Edge or a Tracker's Aim asleep in the Green Descent: one
    // quiet line in the gauge's place (core_sleeps_line).
    final sleeps = widget.modifiers.tower && widget.modifiers.towerCoreSleeps;
    if (sleeps) {
      line1 = Text(
          tr(ref, 'core_sleeps_line').replaceAll(
              '{core}',
              tr(
                  ref,
                  ref.read(playerSessionProvider).professionId == inkerCallingId
                      ? 'edge_label'
                      : 'aim_label')),
          key: const Key('fight_core_sleeps'),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: ts(11, c: fxPaper.withValues(alpha: .8))
              .copyWith(fontStyle: FontStyle.italic));
    }
    // The Descent plays the older cores: Fury and Watchfire as a count.
    if (line1 == null && !_carver) {
      if (_core.core == ProfessionCore.fury) {
        line1 = Text('${tr(ref, 'fury_label')} ${_core.fury}/$furyMax',
            key: const Key('simple_old_core'), style: ts(14, c: fxWindUp));
      } else if (_core.core == ProfessionCore.watchfire) {
        line1 = ValueListenableBuilder<int>(
            valueListenable: _kindlerTick,
            builder: (context, _, __) => Text(
                '${tr(ref, 'watchfire_label')} ${_core.fire}',
                key: const Key('simple_old_core'),
                style: ts(14, c: fxWindUp)));
      }
    }
    final infoKey = _inker
        ? 'edge_label'
        : _kindler
            ? 'fire_label'
            : 'aim_label';
    final castable = known.where(_canPaySpell).length;
    Widget button(Widget child) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46, minWidth: 46),
            child: Center(child: child)));
    final hasButtons = known.isNotEmpty || _drawer;
    return (
      top: SizedBox(
          height: 40,
          child: Row(key: _manaRowKey, children: [
            // The calling's "+1 EDGE / FIRE / AIM" pop over the hero (a
            // zero-size host).
            if (!sleeps)
              if (_buildCoreBar().firstOrNull case final pop?) pop,
            // The gauge takes all the room the meter leaves (the note beside it
            // reads there, never squeezed to nothing).
            if (line1 != null)
              Expanded(
                  // A tap on the gauge says what it gives when full.
                  child: Align(
                      alignment: Alignment.topLeft,
                      child: core == null
                          ? line1
                          : GestureDetector(
                              key: const Key('simple_gauge_tap'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _gaugeRule(core!, infoKey),
                              child: line1))),
            if (core != null)
              _withNewDot(
                  _freshStarterIds(core).isNotEmpty,
                  IconButton(
                      key: const Key('simple_core_info'),
                      tooltip: tr(ref, infoKey),
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.info_outline, color: fxPaper),
                      onPressed: () => _showCoreStarters(core!, infoKey,
                          rule: _gaugeRuleText(core, infoKey)))),
            if (line1 == null) const Spacer(),
            ValueListenableBuilder<int>(
                valueListenable: _drawerTick,
                builder: (context, _, __) => _buildManaMeter()),
          ])),
      buttons: hasButtons
          ? SizedBox(
              height: 44,
              child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    button(SpellsButton(
                        key: const Key('spells_button'),
                        label: tr(ref, 'spells_button_label'),
                        castable: castable,
                        known: known.length,
                        fresh: _freshSpellIds(known).isNotEmpty,
                        color: manaColor,
                        onTap: _foesBusy || _over
                            ? null
                            : () => _openSpellsPanel(known, skills, items))),
                  ])))
          : null,
    );
  }

  /// The calling's gauge and the mana as two short lines of real letters
  /// (12 dp), for the short giants' page where the room beside the hero and
  /// the potion rings is small: "FIL 2/5" then "4/4" (gold when full). With
  /// [info], the 48 dp (i) beside them. No gauge line for a calling without
  /// one (the Drawer) or whose core sleeps.
  /// The Tracker's gauge note: a shot that will scatter, or a called shot on
  /// the table; null when there is none.
  String? _trackerNote() => (_aimApi?.nextScatters() ?? false)
      ? tr(ref, 'aim_scatter_warn')
      : _trackerShotOnTable()
          ? tr(ref, 'aim_called_shot')
          : null;

  Widget _compactCore(TextStyle Function(double, {Color c}) ts,
      {required bool info}) {
    String? core, infoKey;
    String? label;
    var count = 0, top = 0;
    Color color = fxPaper;
    if (_inker) {
      core = 'rogue';
      infoKey = 'edge_label';
      label = tr(ref, 'edge_label');
      count = _inkerEdge;
      top = inkerEdgeTop;
      color = Palette.edgeSteel;
    } else if (_kindler) {
      core = 'cleric';
      infoKey = 'fire_label';
      label = tr(ref, 'fire_label');
      top = _fireApi?.cap() ?? 5;
      count = _core.fire.clamp(0, _fireApi?.cap() ?? 0);
      color = Palette.flame.shade900;
    } else if (_tracker) {
      core = 'ranger';
      infoKey = 'aim_label';
      label = tr(ref, 'aim_label');
      count = _trackerAim;
      top = trackerAimTop;
      color = Palette.aimGreen;
    }
    final sleeps = widget.modifiers.tower && widget.modifiers.towerCoreSleeps;
    if (sleeps) core = null;
    return ListenableBuilder(
        listenable: Listenable.merge(
            [_inkerTick, _kindlerTick, _trackerTick, _drawerTick]),
        builder: (context, _) {
          final full = _mana >= _maxMana && _maxMana > 0;
          final note = core == 'ranger' ? _trackerNote() : null;
          final lines = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The core asleep in the Green Descent: its one quiet line,
                // as on the other pages (core_sleeps_line).
                if (sleeps && (_inker || _tracker))
                  ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 190),
                      child: Text(
                          tr(ref, 'core_sleeps_line').replaceAll('{core}',
                              tr(ref, _inker ? 'edge_label' : 'aim_label')),
                          key: const Key('fight_core_sleeps'),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: ts(11, c: fxPaper.withValues(alpha: .8))
                              .copyWith(
                                  fontStyle: FontStyle.italic,
                                  shadows: gaugeOutline))),
                if (core != null)
                  Text('${label!.toUpperCase()} $count/$top',
                      key: const Key('compact_gauge'),
                      maxLines: 1,
                      softWrap: false,
                      style: ts(12,
                              c: _legibleOn(
                                  Color.lerp(color, Colors.white, .4)!,
                                  Palette.fightInk))
                          .copyWith(shadows: gaugeOutline)),
                // The Tracker's warning and its called shot: the words the
                // gauge's own line carries on the other pages.
                if (note != null)
                  Text(note,
                      key: const Key('compact_gauge_note'),
                      maxLines: 1,
                      softWrap: false,
                      style: ts(11, c: fxPaper.withValues(alpha: .9))
                          .copyWith(shadows: gaugeOutline)),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(manaIcon, size: IconSize.s16, color: manaColor),
                  const SizedBox(width: 2),
                  Text('$_mana/$_maxMana',
                      key: const Key('compact_mana'),
                      maxLines: 1,
                      softWrap: false,
                      style: ts(12, c: full ? inkGold : manaColor)
                          .copyWith(shadows: gaugeOutline)),
                ]),
              ]);
          return Row(
              key: _manaRowKey,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (core != null)
                  GestureDetector(
                      key: const Key('simple_gauge_tap'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _gaugeRule(core!, infoKey!),
                      child: lines)
                else
                  lines,
                if (core != null && info)
                  _withNewDot(
                      _freshStarterIds(core).isNotEmpty,
                      IconButton(
                          key: const Key('simple_core_info'),
                          tooltip: tr(ref, infoKey!),
                          constraints:
                              const BoxConstraints(minWidth: 48, minHeight: 48),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.info_outline, color: fxPaper),
                          onPressed: () => _showCoreStarters(core!, infoKey!,
                              rule: _gaugeRuleText(core, infoKey)))),
              ]);
        });
  }

  /// The ink a face gives: its own (Wisdom in it) and the people's (the
  /// mage naga's swell, rules 39).
  int _manaOf(_FacePreview? p) => (p?.result.manaGained ?? 0) + (p?.ink ?? 0);

  /// What the die in the strip will do, said like "Strike 5": the damage, a
  /// guard, a heal or mana (today's words for each).
  List<({String kind, int n})> _outcomeBits(
      _PartyMember a, _FacePreview? p, int heroBlow) {
    final face = _currentFaces[a.id];
    return [
      if (heroBlow > 0 &&
          (_carver || _tracker || _inker) &&
          (p?.payoff ?? false))
        (kind: 'heavy', n: heroBlow)
      else if (heroBlow > 0)
        (kind: 'hit', n: heroBlow),
      if (face != null && (p?.healing ?? 0) > 0) (kind: 'heal', n: p!.healing),
      if (face != null && (p?.block ?? 0) > 0) (kind: 'guard', n: p!.block),
      if (face != null && _manaOf(p) > 0)
        (kind: 'mana', n: _manaOf(p))
      else if (face != null && face.type == 'Mana' && face.value > 0)
        (kind: 'mana', n: face.value),
      // The meter takes a share of the mana the face gives (rules 28).
      if (_armourMeterOn &&
          face != null &&
          (p?.result.manaGained ?? 0) > 0 &&
          armourMeterFromMana(p!.result.manaGained) > 0)
        (kind: 'guard', n: armourMeterFromMana(p.result.manaGained)),
    ];
  }

  String? _outcomeWord(_PartyMember a, _FacePreview? p, int heroBlow) {
    final face = _currentFaces[a.id];
    // The goblin's own face is not the weapon: the line says what the face
    // gives this turn ("Hit 6, +2 parts"), not the weapon's name.
    // (Rules 40 set the face as its `_hit` record: the same face, as the
    // rule itself reads it, _goblinAssemble.)
    final ownId = face == null ? null : peopleBaseSkillId(face.linkedSkillID);
    if (face != null &&
        face.type == 'Skill' &&
        ownId != null &&
        peopleRuleOfSkillId(ownId) == PeopleRule.goblin &&
        peopleFightApi?.state.machine != null) {
      // The parts the goblin's own face gives with this machine's kit (a
      // Bigger Magazine makes it three).
      final gives = peopleFightApi!.state.machine!.facePartsOf(true);
      final parts =
          tr(ref, gives == 1 ? 'goblin_die_part_one' : 'goblin_die_parts')
              .replaceAll('{n}', '$gives');
      return heroBlow > 0
          ? '${tr(ref, 'goblin_die_hit').replaceAll('{n}', '$heroBlow')}, $parts'
          : parts;
    }
    // The new dice's empty face (rules 28) says only that.
    if (face != null &&
        face.type == 'Skill' &&
        towerShowsEmpty(face.linkedSkillID)) {
      return tr(ref, 'fight_face_empty');
    }
    // The skill's own name leads when the face has one ("Cleave 7").
    final named =
        face != null && face.faceName.isNotEmpty && face.faceName != face.type
            ? face.faceName
            : null;
    // What the face does, in order: damage, heal, guard, mana.
    final bits = <({String kind, int n})>[
      if (heroBlow > 0 &&
          (_carver || _tracker || _inker) &&
          (p?.payoff ?? false))
        (kind: 'heavy', n: heroBlow)
      else if (heroBlow > 0)
        (kind: 'hit', n: heroBlow),
      if (face != null && (p?.healing ?? 0) > 0) (kind: 'heal', n: p!.healing),
      if (face != null && (p?.block ?? 0) > 0) (kind: 'guard', n: p!.block),
      // The mana the face gives, Wisdom's bonus in it (QA's board B: "+1"
      // for a face worth 3); a mana skill's (the Drawer's Dip the Nib) too.
      if (face != null && _manaOf(p) > 0)
        (kind: 'mana', n: _manaOf(p))
      else if (face != null && face.type == 'Mana' && face.value > 0)
        (kind: 'mana', n: face.value),
    ];
    // The troll rogue's random night blades: said in words, never a 0.
    if (_peopleRandomBladesWord(face) case final blades?) {
      return named == null ? blades : '$named: $blades';
    }
    if (bits.isEmpty) {
      // A face that does none of these (a silenced one, a prayer, a nib
      // dipped) still says what it is.
      if (face == null) return null;
      // An empty face (a beginner's die): it says so.
      if (face.faceName.isEmpty) return tr(ref, 'simple_word_empty');
      return face.faceName;
    }
    // A blow that fells its foe for certain says so (the KO rule included).
    final ko =
        (p?.lethal ?? false) ? ' ${tr(ref, 'preview_lethal_label')}' : '';
    // A full bar says its calling's word: HEAVY, AIM (the Called Shot), EDGE.
    final payoffWord = _tracker
        ? tr(ref, 'aim_label').toUpperCase()
        : _inker
            ? tr(ref, 'edge_label').toUpperCase()
            : tr(ref, 'fury_heavy');
    String plain(({String kind, int n}) b) => switch (b.kind) {
          'heavy' => '$payoffWord ${b.n}$ko',
          'hit' => '${named ?? tr(ref, 'colossus_strike')} ${b.n}$ko',
          'heal' => '${tr(ref, 'face_kind_heal')} ${b.n}',
          'guard' => '${tr(ref, 'face_kind_defend')} ${b.n}',
          _ => '${_manaWord()} +${b.n}',
        };
    if (bits.length == 1) {
      final b = bits.first;
      // "Ember Ward: Block 4": the name leads a heal or a guard.
      if (named != null &&
          (b.kind == 'heal' || b.kind == 'guard' || b.kind == 'mana') &&
          named.toLowerCase() != plain(b).split(' ').first.toLowerCase()) {
        return '$named: ${plain(b)}';
      }
      return plain(b);
    }
    // Several things: each named, short ("Stoneskin: hits 42, heals 6").
    String each(({String kind, int n}) b) => switch (b.kind) {
          'heavy' => '${payoffWord.toLowerCase()} ${b.n}$ko',
          'hit' =>
            '${tr(ref, 'simple_word_hits').replaceAll('{n}', '${b.n}')}$ko',
          'heal' => tr(ref, 'simple_word_heals').replaceAll('{n}', '${b.n}'),
          'guard' => tr(ref, 'simple_word_guards').replaceAll('{n}', '${b.n}'),
          _ => '${_manaWord().toLowerCase()} +${b.n}',
        };
    final list = bits.map(each).join(', ');
    return named == null ? list : '$named: $list';
  }

  /// A box over a foe's head (above its line), where a big word lands.
  GlobalKey _foeTopKey(String key) =>
      _cardKeys.putIfAbsent('top:$key', GlobalKey.new);

  /// The names of a fighter's statuses (Burn, Chill, Frozen...), for the line's
  /// screen-reader label.
  List<String> _statusNames(List<StatusEffect> effects) => [
        for (final s in effects) tr(ref, 'status_${s.type.name}_label'),
      ];

  /// The key of the foe the picked die is aimed at, or null.
  String? _towerAimedFoeKey() {
    final a = _towerAimedFigure();
    if (a == null || !a.foe || a.index >= _enemies.length) return null;
    return _enemies[a.index].key;
  }
}

TextStyle _simpleText(double s, Color c) => TextStyle(
        fontFamily: 'PixelifySans',
        fontSize: s,
        color: c,
        fontWeight: FontWeight.w600,
        shadows: const [
          Shadow(color: fxShadow, offset: Offset(1, 0)),
          Shadow(color: fxShadow, offset: Offset(-1, 0)),
          Shadow(color: fxShadow, offset: Offset(0, 1)),
          Shadow(color: fxShadow, offset: Offset(0, -1)),
        ]);

/// [child] centred over [rect]'s top edge, [gap] above it.
Widget _simpleLabel(Rect rect, Widget child, {double gap = 4}) => Positioned(
    left: rect.center.dx - 60,
    width: 120,
    bottom: null,
    top: rect.top - gap,
    child: FractionalTranslation(
        translation: const Offset(0, -1), child: Center(child: child)));

/// One thin line: the health bar, blue dots for guard and orange for
/// afflictions under it, the number beside it when asked.
Widget _simpleLine(
  int hp,
  int maxHp, {
  required double w,
  int guard = 0,
  int afflictions = 0,
  bool number = false,
  double pale = 0,
  bool dim = false,
  List<String> statusNames = const [],
  required TextStyle Function(double, {Color c}) ts,
}) {
  final frac = maxHp <= 0 ? 0.0 : (hp / maxHp).clamp(0.0, 1.0);
  Widget dot(Color c) => Container(
      width: 7,
      height: 7,
      margin: const EdgeInsets.only(right: 3),
      decoration: BoxDecoration(
          color: c,
          shape: BoxShape.circle,
          border: Border.all(color: fxOutline, width: 1)));
  final bar = SizedBox(
      width: w,
      height: 7,
      child: DecoratedBox(
        decoration: BoxDecoration(
            color: fxBlood, border: Border.all(color: fxOutline, width: 1)),
        child: Stack(children: [
          Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                  widthFactor: frac,
                  heightFactor: 1,
                  child: const ColoredBox(color: fxRed))),
          if (pale > 0)
            Positioned(
                left: (frac - pale).clamp(0.0, 1.0) * (w - 2),
                width: min(pale, frac) * (w - 2),
                top: 0,
                bottom: 0,
                child: const ColoredBox(color: fxRedPale)),
        ]),
      ));
  return Opacity(
      opacity: dim ? .4 : 1,
      child: DecoratedBox(
          decoration: BoxDecoration(
              color: fxBacking, borderRadius: BorderRadius.circular(3)),
          child: Padding(
              padding: const EdgeInsets.all(3),
              child: Semantics(
                  label: '$hp / $maxHp',
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (number) ...[
                      Text('$hp', style: ts(14)),
                      const SizedBox(width: 3),
                    ],
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar,
                          const SizedBox(height: 3),
                          Row(children: [
                            for (var i = 0; i < guard; i++) dot(fxGuard),
                            for (var i = 0; i < afflictions; i++)
                              dot(fxAffliction),
                          ]),
                        ]),
                  ])))));
}

/// A ring to tap (a potion, an antidote), its count in its corner and its
/// word under it (QA's newcomer review: nothing named the glass). [lit]: it
/// wants a tap now (a potion under half health), gold and glowing.
Widget _simpleRing(IconData ic, int count, bool enabled, VoidCallback onTap,
        String label, Key key, TextStyle Function(double, {Color c}) ts,
        {bool lit = false}) =>
    Semantics(
        button: true,
        enabled: enabled,
        label: '$label ($count)',
        excludeSemantics: true,
        child: Opacity(
            opacity: enabled ? 1 : .45,
            child: GestureDetector(
                key: key,
                behavior: HitTestBehavior.opaque,
                onTap: enabled ? onTap : null,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                          child: Container(
                              key: lit
                                  ? Key('${(key as ValueKey).value}_lit')
                                  : null,
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                  color: lit ? spellsLitGround : inkBlack,
                                  shape: BoxShape.circle,
                                  boxShadow: lit
                                      ? const [
                                          BoxShadow(
                                              color: spellsLitGlow,
                                              blurRadius: 12)
                                        ]
                                      : null,
                                  border: Border.all(
                                      color: lit ? spellsLitGold : fxPaper,
                                      width: lit ? 3 : 2)),
                              child:
                                  Stack(alignment: Alignment.center, children: [
                                Icon(ic, size: IconSize.s24, color: fxPaper),
                                Positioned(
                                    right: 4,
                                    bottom: 2,
                                    child: Text('$count',
                                        style: ts(10,
                                            c: lit ? spellsLitGold : fxPaper))),
                              ])))),
                  ValueListenableBuilder<bool>(
                      valueListenable: fightRingWordsHidden,
                      builder: (_, hidden, __) => Opacity(
                          opacity: hidden ? 0 : 1,
                          child: Text(label,
                              key: Key('${(key as ValueKey).value}_word'),
                              style:
                                  ts(11, c: lit ? spellsLitGold : fxPaper)))),
                ]))));

/// Builds [builder] over the sprite of [figure] (the box FigureAnchors reads),
/// in this widget's own coordinates, and follows it while it moves (a figure's
/// picture loads after the first frame, a fight's foes come and go). It looks
/// again for a few frames after each build and then rests, so a settled page
/// schedules nothing.
class _SimpleFollow extends StatefulWidget {
  const _SimpleFollow({super.key, required this.figure, required this.builder});

  final GlobalKey figure;
  final Widget Function(Rect rect) builder;

  @override
  State<_SimpleFollow> createState() => _SimpleFollowState();
}

class _SimpleFollowState extends State<_SimpleFollow> {
  Rect? _rect;
  int _calm = 0;

  void _look() {
    if (!mounted) return;
    final global = FigureAnchors.boxOf(widget.figure);
    final me = context.findRenderObject();
    if (global != null && me is RenderBox && me.attached && me.hasSize) {
      final local = MatrixUtils.transformRect(
          Matrix4.tryInvert(me.getTransformTo(null)) ?? Matrix4.identity(),
          global);
      if (_rect == null ||
          (local.topLeft - _rect!.topLeft).distance > .5 ||
          (local.width - _rect!.width).abs() > .5) {
        _calm = 0;
        setState(() => _rect = local);
        return;
      }
    }
    if (++_calm < 12) _again();
  }

  void _again() => WidgetsBinding.instance
    ..scheduleFrame()
    ..addPostFrameCallback((_) => _look());

  @override
  Widget build(BuildContext context) {
    _calm = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
    final r = _rect;
    return r == null
        ? const SizedBox.shrink()
        : Stack(clipBehavior: Clip.none, children: [widget.builder(r)]);
  }
}

/// One figure of the scene, drawn from its own ink box at [k] screen pixels
/// per image pixel, standing on the bottom edge of its box, centred (the same
/// scale for every figure of the scene, so a far figure is a smaller [k]).
/// A foe's own figure as the fight draws it (its front view, cropped to the
/// figure): the end screen's recap shows the one that killed the hero.
Widget foeFigureOf(String enemyId, {double k = 2}) => _SceneFigure(
    asset: bossSouthAsset(enemyId) ??
        _frontAssetOf(enemyId) ??
        enemyFightSprite(enemyId)?.idleAsset,
    k: k);

class _SceneFigure extends StatelessWidget {
  const _SceneFigure(
      {required this.asset, required this.k, this.shadow = true});

  /// The soft shadow at its feet: off for a foe in the air, whose shadow is
  /// the one on the floor under it (one shadow per foe, the user's note of
  /// 30 December 2026).
  final bool shadow;

  /// Null: no picture of this fighter exists (a last resort no foe reaches
  /// today): a neutral dark silhouette, never someone else's picture.
  final String? asset;
  final double k;

  @override
  Widget build(BuildContext context) => asset == null
      ? SizedBox(
          width: 24 * k,
          height: 44 * k,
          child: CustomPaint(painter: _SilhouettePainter()))
      : _picture(asset!);

  Widget _picture(String asset) => FutureBuilder<BossFrame>(
      future: _plainFrameOf(asset),
      // Decoded already (by the fire): drawn on the first frame.
      initialData: _plainFramesDone[asset],
      builder: (context, snap) {
        final f = snap.data;
        // Before the picture loads, a box of about its size, so the effects
        // and numbers aimed at it already land on the figure's place.
        if (f == null) return SizedBox(width: 24 * k, height: 44 * k);
        final w = f.box.width * k, h = f.box.height * k;
        return SizedBox(
            width: w,
            height: h,
            child: Stack(clipBehavior: Clip.none, children: [
              // Its contact shadow on the floor, in whole pixels.
              if (shadow)
                Positioned(
                    left: w * .08,
                    width: w * .84,
                    // Five pixel rows, two behind the feet and three in
                    // front of them.
                    bottom: -3 * k,
                    height: 5 * k,
                    child: CustomPaint(
                        key: const Key('fight_contact_shadow'),
                        painter: FightContactShadowPainter(px: k))),
              Positioned.fill(
                  child: heroBreathAssetOf(asset) != null
                      // The hero seen from behind breathes slowly (fight_hero_breath.dart);
                      // the still when it must.
                      ? HeroBreathLayer(asset: asset, still: f)
                      : CustomPaint(
                          key: const Key('fight_figure_painted'),
                          painter: _SceneFigurePainter(f))),
            ]));
      });
}

class _SilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF14161C)
      ..isAntiAlias = false;
    final w = size.width, h = size.height;
    canvas.drawCircle(Offset(w / 2, h * .16), w * .22, p);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .15, h * .32, w * .7, h * .68),
            Radius.circular(w * .2)),
        p);
  }

  @override
  bool shouldRepaint(_SilhouettePainter old) => false;
}

class _SceneFigurePainter extends CustomPainter {
  _SceneFigurePainter(this.frame);

  final BossFrame frame;

  @override
  void paint(Canvas canvas, Size size) {
    // A figure too dark for the floor: a 1 px warm rim round it (one pixel
    // of the picture, drawn behind in four directions).
    if (frame.dark) {
      final px = size.width / frame.box.width;
      final rim = Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false
        ..colorFilter =
            const ColorFilter.mode(Palette.apolloSand, BlendMode.srcIn);
      for (final d in [
        Offset(px, 0),
        Offset(-px, 0),
        Offset(0, px),
        Offset(0, -px),
      ]) {
        canvas.drawImageRect(
            frame.image, frame.box, (Offset.zero & size).shift(d), rim);
      }
    }
    canvas.drawImageRect(
        frame.image,
        frame.box,
        Offset.zero & size,
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false);
  }

  @override
  bool shouldRepaint(_SceneFigurePainter old) => old.frame != frame;
}

/// Four gold corners, tight round a figure: the one it is aimed at, the one that
/// acts.
class _CornersPainter extends CustomPainter {
  const _CornersPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..isAntiAlias = false;
    final l = min(12.0, min(size.width, size.height) / 3);
    for (final (x, y, dx, dy) in [
      (0.0, 0.0, 1.0, 1.0),
      (size.width, 0.0, -1.0, 1.0),
      (0.0, size.height, 1.0, -1.0),
      (size.width, size.height, -1.0, -1.0),
    ]) {
      canvas.drawLine(Offset(x, y), Offset(x + dx * l, y), p);
      canvas.drawLine(Offset(x, y), Offset(x, y + dy * l), p);
    }
  }

  @override
  bool shouldRepaint(_CornersPainter old) => old.color != color;
}

/// A white flash over the figure whenever its health drops: the blow landed.
class _HitFlash extends StatefulWidget {
  const _HitFlash({required this.hp, required this.child});

  final int hp;
  final Widget child;

  @override
  State<_HitFlash> createState() => _HitFlashState();
}

class _HitFlashState extends State<_HitFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 260));

  @override
  void didUpdateWidget(_HitFlash old) {
    super.didUpdateWidget(old);
    if (widget.hp < old.hp &&
        !(MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) => ColorFiltered(
          colorFilter: ColorFilter.mode(
              Colors.white
                  .withValues(alpha: _c.isAnimating ? .75 * (1 - _c.value) : 0),
              BlendMode.srcATop),
          child: child));
}
