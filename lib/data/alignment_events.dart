import 'dart:math';

import '../models/story_node.dart';

/// The alignment layer of the excursion system: a Good character is
/// stalked by demons, an Evil one by angels, and a Neutral one is courted
/// by both -- small temptation scenes that nudge the score one way or the
/// other, two of which open a proper quest ("hunt the other side's
/// creature") that in turn lets the hunted side come looking. All rolled
/// on the same story-transition hook as an ordinary excursion (see
/// [maybeAlignmentEvent]) and drawn from enemies.json's own
/// `hunterAlignment`/`hunterTier` fields, so a new hunter is a data row,
/// not code.
///
/// The odds (v1.178, measured with the playthrough simulator): a hunter
/// every 3 or so fights' worth of road a run rather than 6 or 7, so the
/// ambush stays an event and not the most common fight on the road.
const double hunterBaseChance = 0.06;
const double hunterChancePerAlignmentPoint = 0.0015;
const double hunterChanceCap = 0.15;
const double _neutralHunterChance = 0.02;
const double _neutralHunterChancePerPoint = 0.002;
const double temptationChance = 0.10;

/// Rolls after an ambush before the next one can come: the hunted get a
/// breather (see [maybeAlignmentEvent]'s `rollsSinceAmbush`).
const int hunterCooldownRolls = 5;

/// Alignment magnitude at which the label stops being Neutral (mirrors
/// PlayerSession.alignmentLabel's thresholds).
const int alignmentThreshold = 20;

const String lightQuestId = 'q_temptation_light';
const String darkQuestId = 'q_temptation_dark';

/// The hunter side that is after this character right now, if any:
/// 'Good' hunters (demons) come for a Good character or one who took the
/// angel's charge; 'Evil' hunters (angels) come for an Evil character or
/// one who struck the demon's bargain. Null when nobody is hunting.
///
/// A temptation quest comes first: it can only be finished against its
/// own quarry, so a character who struck the demon's bargain and has since
/// grown Good still meets the angels it asked for.
String? huntedSideFor({
  required int alignmentScore,
  required List<String> activeQuestIds,
}) {
  if (activeQuestIds.contains(lightQuestId)) return 'Good';
  if (activeQuestIds.contains(darkQuestId)) return 'Evil';
  if (alignmentScore >= alignmentThreshold) return 'Good';
  if (alignmentScore <= -alignmentThreshold) return 'Evil';
  return null;
}

/// Odds a hunter ambushes this transition -- rises with how far the score
/// sits past the threshold, capped. Under it (v5.2 step 6, the user: "a
/// neutral player should be hunted lightly by both"), [_neutralHunterChance]
/// and [_neutralHunterChancePerPoint] a point, meeting the curve at the
/// threshold.
double hunterChanceFor(int alignmentScore) {
  final lean = alignmentScore.abs();
  if (lean < alignmentThreshold) {
    return _neutralHunterChance + lean * _neutralHunterChancePerPoint;
  }
  final past = lean - alignmentThreshold;
  return min(
    hunterChanceCap,
    hunterBaseChance + past * hunterChancePerAlignmentPoint,
  );
}

/// The side that hunts a Neutral character of [alignmentScore] this time:
/// drawn by the lean ('Good' hunters come for the character leaning
/// Good), even at 0.
String neutralHuntedSide(int alignmentScore, Random random) =>
    random.nextInt(2 * alignmentThreshold + 1) -
            alignmentThreshold +
            alignmentScore >=
        0
    ? 'Good'
    : 'Evil';

/// Every hunter enemy id in [enemies] that hunts [side] and fits
/// [chapter]: tier-1 hunters through chapter 2, either tier from chapter
/// 3 on.
List<String> hunterPoolFor({
  required Map<String, dynamic> enemies,
  required String side,
  required int chapter,
}) {
  final pool = <String>[];
  for (final entry in enemies.entries) {
    final enemy = entry.value as Map<String, dynamic>;
    if (enemy['hunterAlignment']?.toString() != side) continue;
    final tier = (enemy['hunterTier'] as num?)?.toInt() ?? 1;
    if (chapter <= 2 && tier > 1) continue;
    if (((enemy['minChapter'] as num?)?.toInt() ?? 1) > chapter) continue;
    pool.add(entry.key);
  }
  return pool;
}

/// True for an enemy that only ever appears as a hunter (an alignment
/// hunter, or a rival clan's `hunterOnly` one, see rival_hunters.dart), so
/// the ordinary excursion/expedition pools leave it out. An alignment
/// hunter met on the roads anyway (the cultists, the zealots: `hunterOnly`
/// false) stays in them.
bool isHunterEnemy(Map<String, dynamic>? enemy) =>
    enemy?['hunterOnly'] == true ||
    ((enemy?['hunterAlignment']?.toString() ?? '').isNotEmpty &&
        enemy?['hunterOnly'] != false);

/// Whether [chain] (an alignment event, see [maybeAlignmentEvent]) is a
/// hunter's ambush rather than a temptation.
bool isHunterAmbushChain(List<StoryNode> chain) =>
    chain.isNotEmpty && chain.first.choices.any((c) => c.isHunterAmbush);

const List<String> _angelAmbushEn = [
  'The air goes white and still. A figure in burning armour descends the '
      'street as if it were a stair, and its eyes, when they find you, hold '
      'no mercy at all. "Your ledger is known to us," it says.',
  'Bells that no church is ringing. A shape of light steps out of the '
      'glare with a blade like a shard of noon, and speaks your name as a '
      'sentence already passed.',
  'Every shadow on the road points the same way, at you. The light that '
      'casts them has a face, and the face has been reading your deeds '
      'aloud for some time.',
  'A feather drifts down, white as salt, and where it touches the ground '
      'the mud dries and cracks. The thing that shed it lands behind it, '
      'wings folding like a verdict closing.',
  'Rain stops in the air and hangs there. Between the drops walks a '
      'soldier of the Choir, sword already drawn, and it does not ask your '
      'name. It knows it.',
  'The wayside shrine flares, too bright to look at. When your eyes clear '
      'there is a sentinel standing where the saint was, and the saint is '
      'not coming back.',
];
const List<String> _angelAmbushFr = [
  "L'air devient blanc et immobile. Une silhouette en armure de flammes "
      "descend la rue comme un escalier, et ses yeux, lorsqu'ils vous "
      'trouvent, ne portent aucune pitié. « Votre registre nous est connu », '
      'dit-elle.',
  "Des cloches qu'aucune église ne fait sonner. Une forme de lumière sort "
      "de l'éblouissement, une lame comme un éclat de midi à la main, et "
      'prononce votre nom comme une sentence déjà rendue.',
  'Toutes les ombres de la route pointent dans la même direction : vers '
      'vous. La lumière qui les projette a un visage, et ce visage lit vos '
      'actes à voix haute depuis un moment déjà.',
  "Une plume descend, blanche comme le sel, et là où elle touche le sol la "
      "boue sèche et se fend. La chose qui l'a perdue se pose derrière elle, "
      'les ailes se refermant comme un verdict.',
  "La pluie s'arrête en l'air et y reste suspendue. Entre les gouttes "
      "avance un soldat du Chœur, l'épée déjà tirée, et il ne demande pas "
      'votre nom. Il le connaît.',
  "Le sanctuaire du bord de la route s'embrase, trop vif pour être regardé. "
      "Quand votre vue revient, une sentinelle se tient là où était le "
      "saint, et le saint ne reviendra pas.",
];
const List<String> _demonAmbushEn = [
  'The shadows at the edge of the road peel up like burnt paper. Something '
      'with too many joints unfolds from them, grinning. "The good ones," it '
      'purrs, "always taste of regret."',
  'A smell of hot iron, then laughter from nowhere. The thing that steps '
      'out wears a face it clearly stole, and it has been waiting for you '
      'specifically.',
  'A beggar by the road asks for a coin in a voice that is almost right. '
      'When you look again the beggar has too many teeth, and is no longer '
      'asking.',
  'The milestone ahead has your name carved on it, freshly. Something '
      'sits on top of it, swinging its heels, and applauds as you come '
      'into view.',
  'Every dog in the hamlet starts howling at once, then stops. In the '
      'silence, a thing made of cinders and bad intentions climbs out of '
      'the well and wipes its hands.',
  'Your own shadow stretches ahead of you, then keeps going when you '
      'stop. It turns around at the next bend, and it is not yours any '
      'more.',
];
const List<String> _demonAmbushFr = [
  'Les ombres au bord de la route se décollent comme du papier brûlé. '
      "Quelque chose aux articulations trop nombreuses s'en déplie, "
      'souriant. « Les justes, ronronne-t-il, ont toujours un goût de '
      'regret. »',
  'Une odeur de fer chaud, puis un rire venu de nulle part. La chose qui '
      "s'avance porte un visage manifestement volé, et c'est vous, "
      "précisément, qu'elle attendait.",
  "Un mendiant au bord de la route réclame une pièce d'une voix presque "
      'juste. Au second regard, le mendiant a trop de dents, et ne réclame '
      'plus rien.',
  'La borne devant vous porte votre nom, gravé de frais. Quelque chose est '
      'assis dessus, les talons ballants, et applaudit en vous voyant '
      'arriver.',
  "Tous les chiens du hameau se mettent à hurler d'un coup, puis se "
      "taisent. Dans le silence, une chose faite de cendres et de mauvaises "
      "intentions sort du puits et s'essuie les mains.",
  "Votre ombre s'allonge devant vous, puis continue quand vous vous "
      "arrêtez. Au tournant suivant, elle se retourne, et ce n'est plus la "
      'vôtre.',
];

/// Why a hunter came, for the detour's context card: the side it serves
/// and what drew it, and that it comes more often the further the
/// character's alignment leans.
const String _angelHuntReasonEn =
    'Hunted: the Choir sends its angels after those whose deeds lean to '
    'Evil, or who struck the Pit\'s bargain. The further you lean, the more '
    'often they come.';
const String _angelHuntReasonFr =
    'Traqué : le Chœur envoie ses anges contre ceux dont les actes penchent '
    'vers le Mal, ou qui ont conclu le marché de la Fosse. Plus vous '
    'penchez, plus ils viennent souvent.';
const String _demonHuntReasonEn =
    'Hunted: the Pit sends its demons after those whose deeds lean to Good, '
    'or who took the Choir\'s charge. The further you lean, the more often '
    'they come.';
const String _demonHuntReasonFr =
    'Traqué : la Fosse envoie ses démons contre ceux dont les actes penchent '
    'vers le Bien, ou qui ont accepté la mission du Chœur. Plus vous '
    'penchez, plus ils viennent souvent.';

/// Why a temptation happens, for the detour's context card.
const String _temptationReasonEn =
    'Courted: the Choir and the Pit both want those who have not chosen a '
    'side. Your answer moves your alignment.';
const String _temptationReasonFr =
    "Courtisé : le Chœur et la Fosse veulent tous deux ceux qui n'ont pas "
    'encore choisi leur camp. Votre réponse déplace votre alignement.';

/// Narrative's lines for the orders and forces that hunt by alignment
/// (docs/proposals/territory-texts.md 5c), the angels and the demons
/// keeping their own: `{name}` the fighter, `{cry}` its battle cry.
const String _orderHuntsEvilEn =
    '{name} was waiting where the road bends. You have left too many dead '
    'behind you for the light to ignore, and this one has come to settle '
    'it. {cry}';
const String _orderHuntsEvilFr =
    '{name} attendait au tournant. Vous avez laissé trop de morts derrière '
    'vous pour que la lumière l’ignore, et ce chasseur est venu régler le '
    'compte. {cry}';
const String _forceHuntsGoodEn =
    '{name} steps out of the dark where the road bends. You have kept your '
    'hands clean, and the dark has noticed. {cry}';
const String _forceHuntsGoodFr =
    '{name} sort de l’ombre au tournant. Vous avez gardé les mains propres, '
    'et l’ombre l’a remarqué. {cry}';
const String _goodHuntsNeutralEn =
    '{name} blocks the road. “You have not chosen,” {name} says, “and both '
    'sides have noticed. I am only the first to say it.” {cry}';
const String _goodHuntsNeutralFr =
    '{name} barre la route. « Vous n’avez pas choisi, dit {name}, et les '
    'deux camps l’ont remarqué. Je ne suis que le premier à vous le dire. » '
    '{cry}';
const String _evilHuntsNeutralEn =
    '{name} is sitting in the road as though it had been there for years. '
    '“You have not chosen. We do not mind. Chosen ones are so much less '
    'amusing.” {cry}';
const String _evilHuntsNeutralFr =
    '{name} se tient au milieu de la route, comme depuis des années. « Vous '
    'n’avez pas choisi. Cela nous est égal. Les élus sont tellement moins '
    'amusants. » {cry}';

const String _orderHuntReasonEn =
    'Hunted: the good orders send their own after those whose deeds lean '
    'to Evil. The further you lean, the more often they come.';
const String _orderHuntReasonFr =
    'Traqué : les ordres du Bien envoient les leurs contre ceux dont les '
    'actes penchent vers le Mal. Plus vous penchez, plus ils viennent '
    'souvent.';
const String _forceHuntReasonEn =
    'Hunted: the dark sends its own after those whose deeds lean to Good. '
    'The further you lean, the more often they come.';
const String _forceHuntReasonFr =
    'Traqué : l’ombre envoie les siens contre ceux dont les actes penchent '
    'vers le Bien. Plus vous penchez, plus ils viennent souvent.';

const String _neutralHuntReasonEn =
    'Hunted: you have not chosen a side, and both sides have noticed. They '
    'come now and then; lean one way, and the other side comes more often.';
const String _neutralHuntReasonFr =
    'Traqué : vous n’avez pas choisi de camp, et les deux l’ont remarqué. '
    'Ils viennent de temps à autre ; penchez d’un côté, et l’autre viendra '
    'plus souvent.';

/// A one-node ambush chain for a hunter of [side] ('Good' hunters are
/// demons and the evil forces; 'Evil' hunters are angels and the good
/// orders), or null if [enemies] holds no such hunter for [chapter].
/// [neutral]: the character has not chosen (hunted lightly by both).
StoryNode? buildHunterAmbushNode({
  required Map<String, dynamic> enemies,
  required String side,
  required int chapter,
  required Random random,
  bool neutral = false,
}) {
  final pool = hunterPoolFor(enemies: enemies, side: side, chapter: chapter);
  if (pool.isEmpty) return null;
  final enemyId = pool[random.nextInt(pool.length)];
  final enemy = enemies[enemyId] as Map<String, dynamic>? ?? const {};
  final isAngel = side == 'Evil';
  // The angels and the demons (or a hunter of no written kind) keep their
  // own lines; the orders and forces take Narrative's.
  final kind = enemy['kind']?.toString() ?? '';
  final otherworldly = kind.isEmpty || kind == 'angel' || kind == 'demon';
  final String description;
  final String descriptionFr;
  if (!neutral && otherworldly) {
    final en = isAngel ? _angelAmbushEn : _demonAmbushEn;
    final fr = isAngel ? _angelAmbushFr : _demonAmbushFr;
    final idx = random.nextInt(en.length);
    description = en[idx];
    descriptionFr = fr[idx];
  } else {
    String text(String key) => enemy[key]?.toString() ?? '';
    final nameFr = text('enemyName_fr').isEmpty
        ? text('enemyName')
        : text('enemyName_fr');
    final cryFr = text('battleCry_fr').isEmpty
        ? text('battleCry')
        : text('battleCry_fr');
    String fill(String line, String name, String cry) =>
        line.replaceAll('{name}', name).replaceAll('{cry}', cry).trim();
    // The side that hunts: the good orders hunt the Evil ('Evil' side).
    final good = isAngel;
    description = fill(
      neutral
          ? (good ? _goodHuntsNeutralEn : _evilHuntsNeutralEn)
          : (good ? _orderHuntsEvilEn : _forceHuntsGoodEn),
      text('enemyName'),
      text('battleCry'),
    );
    descriptionFr = fill(
      neutral
          ? (good ? _goodHuntsNeutralFr : _evilHuntsNeutralFr)
          : (good ? _orderHuntsEvilFr : _forceHuntsGoodFr),
      nameFr,
      cryFr,
    );
  }
  return StoryNode(
    id: 'hunter_${enemyId}_${random.nextInt(1 << 30)}',
    description: description,
    descriptionFr: descriptionFr,
    contextNote: neutral
        ? _neutralHuntReasonEn
        : otherworldly
        ? (isAngel ? _angelHuntReasonEn : _demonHuntReasonEn)
        : isAngel
        ? _orderHuntReasonEn
        : _forceHuntReasonEn,
    contextNoteFr: neutral
        ? _neutralHuntReasonFr
        : otherworldly
        ? (isAngel ? _angelHuntReasonFr : _demonHuntReasonFr)
        : isAngel
        ? _orderHuntReasonFr
        : _forceHuntReasonFr,
    choices: [
      StoryChoice(
        text: 'Stand and fight',
        textFr: 'Faire face',
        nextId: '',
        triggerEnemyId: enemyId,
        isHunterAmbush: true,
      ),
    ],
  );
}

class _Temptation {
  const _Temptation({
    required this.en,
    required this.fr,
    required this.acceptEn,
    required this.acceptFr,
    required this.refuseEn,
    required this.refuseFr,
    this.acceptAlignment = 0,
    this.acceptGold = 0,
    this.refuseAlignment = 0,
    this.refuseGold = 0,
    this.acceptQuestId,
    this.isAngelic = true,
  });

  final String en;
  final String fr;
  final String acceptEn;
  final String acceptFr;
  final String refuseEn;
  final String refuseFr;
  final int acceptAlignment;
  final int acceptGold;
  final int refuseAlignment;
  final int refuseGold;
  final String? acceptQuestId;
  final bool isAngelic;
}

const List<_Temptation> _temptations = [
  _Temptation(
    en:
        'A woman in white kneels beside a beggar whose hands have been '
        'broken for stealing. When she looks up at you her eyes are far too '
        'bright to be a woman\'s. "Give what you can," she says. "It will '
        'be remembered."',
    fr:
        'Une femme en blanc est agenouillée près d\'un mendiant dont on a '
        'brisé les mains pour vol. Lorsqu\'elle lève les yeux vers vous, ils '
        'sont bien trop lumineux pour être ceux d\'une femme. « Donnez ce '
        'que vous pouvez, dit-elle. On s\'en souviendra. »',
    acceptEn: 'Give him 25 gold',
    acceptFr: 'Lui donner 25 or',
    refuseEn: 'Walk on',
    refuseFr: 'Passer son chemin',
    acceptAlignment: 8,
    acceptGold: -25,
    refuseAlignment: -2,
  ),
  _Temptation(
    en:
        'A child\'s satchel lies in the mud, split open, coins scattered '
        'across the cobbles. Somewhere behind you a very soft voice '
        'observes that nobody is watching. Somewhere ahead, a fainter one '
        'says the child will come back for it.',
    fr:
        'La besace d\'un enfant gît dans la boue, éventrée, des pièces '
        'éparpillées sur les pavés. Derrière vous, une voix très douce fait '
        'remarquer que personne ne regarde. Devant, une voix plus ténue dit '
        'que l\'enfant reviendra la chercher.',
    acceptEn: 'Gather the coins back into the satchel and leave it',
    acceptFr: 'Remettre les pièces dans la besace et la laisser',
    refuseEn: 'Pocket the coins (+30 gold)',
    refuseFr: 'Empocher les pièces (+30 or)',
    acceptAlignment: 8,
    refuseAlignment: -6,
    refuseGold: 30,
  ),
  _Temptation(
    en:
        'A drunk snores against a wall, his purse hanging open on his belt. '
        'The shadow beside him is longer than the lamplight allows, and it '
        'chuckles. "He\'d only drink it," it says, reasonably.',
    fr:
        'Un ivrogne ronfle contre un mur, sa bourse béante à la ceinture. '
        'L\'ombre à côté de lui est plus longue que la lanterne ne le '
        'permet, et elle ricane. « Il ne ferait que le boire », dit-elle, '
        'raisonnablement.',
    acceptEn: 'Take the purse (+45 gold)',
    acceptFr: 'Prendre la bourse (+45 or)',
    refuseEn: 'Leave him be',
    refuseFr: 'Le laisser tranquille',
    acceptAlignment: -8,
    acceptGold: 45,
    refuseAlignment: 3,
    isAngelic: false,
  ),
  _Temptation(
    en:
        'A merchant\'s ledger sits open on an unattended counter, and a '
        'voice like warm smoke points out how easily one figure could '
        'become another. "Nobody checks these," it says. "Nobody ever '
        'checks."',
    fr:
        'Le registre d\'un marchand est resté ouvert sur un comptoir '
        'désert, et une voix comme une fumée tiède fait remarquer combien '
        'un chiffre pourrait aisément en devenir un autre. « Personne ne '
        'vérifie ces choses-là, dit-elle. Personne, jamais. »',
    acceptEn: 'Alter the sum in your favour (+60 gold)',
    acceptFr: 'Modifier la somme à votre avantage (+60 or)',
    refuseEn: 'Close the ledger',
    refuseFr: 'Refermer le registre',
    acceptAlignment: -10,
    acceptGold: 60,
    refuseAlignment: 3,
    isAngelic: false,
  ),
  _Temptation(
    en:
        'A figure in plain grey with a soldier\'s bearing falls into step '
        'beside you. "A creature of the pit walks these streets wearing a '
        'stolen face," it says. "Hunt it down, and you will be counted '
        'among the just." It does not wait for an answer before it is '
        'gone.',
    fr:
        'Une silhouette en gris, au port de soldat, se met à marcher à '
        'votre hauteur. « Une créature de la fosse arpente ces rues sous un '
        'visage volé, dit-elle. Traquez-la, et vous serez compté parmi les '
        'justes. » Elle n\'attend pas de réponse avant de disparaître.',
    acceptEn: 'Take up the charge',
    acceptFr: 'Accepter la mission',
    refuseEn: 'Let it pass',
    refuseFr: 'Ne pas relever',
    acceptQuestId: lightQuestId,
  ),
  _Temptation(
    en:
        'Something sits on a wall above you with its legs crossed, idly '
        'juggling three coins that catch no light. "Their sentinel sniffs '
        'at your heels," it says. "Put it down for me, and I will pay in '
        'gold and in secrets. I am very generous with both."',
    fr:
        'Quelque chose est assis sur un mur au-dessus de vous, jambes '
        'croisées, jonglant distraitement avec trois pièces qui ne '
        'reflètent aucune lumière. « Leur sentinelle renifle vos talons, '
        'dit-il. Abattez-la pour moi, et je paierai en or et en secrets. Je '
        'suis très généreux des deux. »',
    acceptEn: 'Strike the bargain',
    acceptFr: 'Conclure le marché',
    refuseEn: 'Refuse',
    refuseFr: 'Refuser',
    refuseAlignment: 2,
    acceptQuestId: darkQuestId,
    isAngelic: false,
  ),
];

/// A one-node temptation scene for a Neutral character, or null when
/// every temptation is spent (both quests already taken or done, and the
/// plain scenes are always eligible, so in practice only the quest offers
/// ever drop out).
StoryNode? buildTemptationNode({
  required List<String> activeQuestIds,
  required List<String> completedQuestIds,
  required Random random,
}) {
  final pool = _temptations.where((t) {
    final questId = t.acceptQuestId;
    if (questId == null) return true;
    return !activeQuestIds.contains(questId) &&
        !completedQuestIds.contains(questId);
  }).toList();
  if (pool.isEmpty) return null;
  final t = pool[random.nextInt(pool.length)];
  return StoryNode(
    id: 'temptation_${random.nextInt(1 << 30)}',
    description: t.en,
    descriptionFr: t.fr,
    contextNote: _temptationReasonEn,
    contextNoteFr: _temptationReasonFr,
    choices: [
      StoryChoice(
        text: t.acceptEn,
        textFr: t.acceptFr,
        nextId: '',
        alignmentMod: t.acceptAlignment,
        goldMod: t.acceptGold,
        questIDToProgress: t.acceptQuestId,
      ),
      StoryChoice(
        text: t.refuseEn,
        textFr: t.refuseFr,
        nextId: '',
        alignmentMod: t.refuseAlignment,
        goldMod: t.refuseGold,
      ),
    ],
  );
}

/// Rolls this transition's alignment event, if any: a hunter ambush for a
/// hunted character, a temptation for a Neutral one. Returns a one-node
/// chain to play as an excursion, or null (the common case). [enabled] is
/// the player's settings toggle. [rollsSinceAmbush] counts the rolls since
/// the last ambush (see PlayerSession.alignmentRollsSinceAmbush): within
/// [hunterCooldownRolls] of one, no hunter comes.
/// The first chapter a hunter or a temptation can find the party in.
const int _firstHuntChapter = 2;

List<StoryNode>? maybeAlignmentEvent({
  required int alignmentScore,
  required List<String> activeQuestIds,
  required List<String> completedQuestIds,
  required Map<String, dynamic> enemies,
  required int chapter,
  required Random random,
  bool enabled = true,
  int rollsSinceAmbush = hunterCooldownRolls,
}) {
  // Chapter 1 is the flight from the city: nobody has caught the scent
  // yet, whatever the character's past.
  if (!enabled || chapter < _firstHuntChapter) return null;
  final side = huntedSideFor(
    alignmentScore: alignmentScore,
    activeQuestIds: activeQuestIds,
  );
  if (side != null) {
    if (rollsSinceAmbush < hunterCooldownRolls) return null;
    if (random.nextDouble() >= hunterChanceFor(alignmentScore)) return null;
    final node = buildHunterAmbushNode(
      enemies: enemies,
      side: side,
      chapter: chapter,
      random: random,
    );
    return node == null ? null : [node];
  }
  // Neutral: hunted lightly by both sides, then courted.
  if (rollsSinceAmbush >= hunterCooldownRolls &&
      random.nextDouble() < hunterChanceFor(alignmentScore)) {
    final node = buildHunterAmbushNode(
      enemies: enemies,
      side: neutralHuntedSide(alignmentScore, random),
      chapter: chapter,
      random: random,
      neutral: true,
    );
    if (node != null) return [node];
  }
  if (random.nextDouble() >= temptationChance) return null;
  final node = buildTemptationNode(
    activeQuestIds: activeQuestIds,
    completedQuestIds: completedQuestIds,
    random: random,
  );
  return node == null ? null : [node];
}
