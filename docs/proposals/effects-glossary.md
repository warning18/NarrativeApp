# Fight effects glossary: the words (EN and FR)

For the user's glossary of fight effects in the Tower and the Descent
(effects only, no skills). Rules read from Core's sheet
`docs/proposals/fight-effects-rules.md` (claude/core-glossary @3b7058610).
Each entry: **name** (as the game shows it), a **line** (about 45 characters,
plain words) and a **detail** (2 or 3 short sentences: what it does, how long,
how it stacks, how it ends). Proposed keys: `glossary_<id>` (name, when the game
has none), `glossary_<id>_line`, `glossary_<id>_detail`. French uses a
non-breaking space before `: ; ! ? %`. `{n}` is a figure Core fills from its
tables, so no number is typed in the text; "a few turns" means the rule's
duration. Same words as the cards and the fight log: Stun, Weaken, Frozen,
Chill, Charge/Shocked, Poison, Burn; « manche » for a round, « santé » not
« vie », « ennemi ».

Questions for Core are marked **(?)** at the end.

## 1. Statuses

| id | EN name | line | detail | FR name | ligne | détail |
|---|---|---|---|---|---|---|
| poison | Poison | Loses health at the start of its turn. | Takes damage at the start of each of its turns, for a few turns. One poison at a time: a new one replaces the old. The Mire’s oath adds to it. A cleanse or an Antidote ends it. | Poison | Perd de la santé au début de son tour. | Subit des dégâts au début de chacun de ses tours, pendant quelques tours. Un seul poison à la fois : un nouveau remplace l’ancien. Le serment des Cours s’y ajoute. Un remède ou un antidote le fait cesser. |
| burn | Burn | Fire damage at the start of its turn. | Takes fire damage at the start of each of its turns. A new burn never cools a bigger one: the stronger and the longer is kept. Water or Ice puts it out. | Brûlure | Dégâts de feu au début de son tour. | Subit des dégâts de feu au début de chacun de ses tours. Une nouvelle brûlure ne refroidit jamais une plus forte\u00a0: la plus forte et la plus longue est gardée. L’eau ou la glace l’éteint. |
| stun | Stun | Loses its next turn. | A stunned hero does not roll. A stunned enemy makes no move and drops a blow it was winding up. It lasts one turn. | Étourdissement | Perd son prochain tour. | Un héros étourdi ne lance pas son dé. Un ennemi étourdi n’agit pas et perd le coup qu’il préparait. Cela dure un tour. |
| weaken | Weaken | Its hits deal less damage. | Cuts every hit it deals by a share, for a few turns. A new weaken replaces the old one. Several sources of weakness add up. | Affaiblissement | Ses coups font moins de dégâts. | Réduit d’une part chaque coup qu’il inflige, pendant quelques tours. Un nouvel affaiblissement remplace l’ancien. Plusieurs sources de faiblesse s’additionnent. |
| frozen | Frozen | Loses its next turn, and shatters. | A frozen fighter loses its next turn. A blow with no element shatters the ice and lands as a sure critical. Fire melts it. | Gel | Perd son prochain tour, et se brise. | Un combattant gelé perd son prochain tour. Un coup sans élément brise la glace et frappe en critique assuré. Le feu la fait fondre. |
| shrugged | Quick recovery | A long stun costs you one round only. | In the Tower and the Descent, a hero who lost the last round and is still stunned or frozen gets back up: the second turn is not lost. Foes and companions do not. The fight log says “No effect!” when it happens. | Remise sur pied | Un long étourdissement ne vous coûte qu’une manche. | Dans la Tour et la Descente, un héros qui a perdu la manche précédente et reste étourdi ou gelé se relève : le second tour n’est pas perdu. Les ennemis et les compagnons n’en profitent pas. Le journal du combat dit « Sans effet ! » quand cela arrive. |

## 2. Element stacks and reactions

| id | EN name | line | detail | FR name | ligne | détail |
|---|---|---|---|---|---|---|
| chill | Chill | Ice builds Chill. Enough freezes. | Each Ice hit adds a stack, and each stack cuts the carrier’s hits. At {n} stacks it freezes and the stacks clear. It loses one stack each turn, and a Fire hit melts it. | Froid | La glace donne du Froid. Assez, et ça gèle. | Chaque coup de glace ajoute un cumul, et chaque cumul réduit les coups de la cible. À {n} cumuls elle gèle et les cumuls disparaissent. Elle perd un cumul par tour, et un coup de feu le fait fondre. |
| charge | Charge | Lightning builds Charge. Enough stuns. | Each Lightning hit adds a stack. At {n} stacks the charge goes off and the carrier is shocked: it loses a turn. It loses one stack each turn. | Charge | La foudre donne de la Charge. Assez, et ça étourdit. | Chaque coup de foudre ajoute un cumul. À {n} cumuls la charge se décharge et la cible est électrisée\u00a0: elle perd un tour. Elle perd un cumul par tour. |
| shocked | Shocked | A discharged Charge: it loses a turn. | Charge that went off. The carrier loses its next turn, like a stun. A boss or a foe in phases resists it. | Électrisé | Une Charge déchargée\u00a0: un tour perdu. | Une Charge qui s’est déchargée. La cible perd son prochain tour, comme un étourdissement. Un boss ou un ennemi à phases y résiste. |
| conduct | Conduct | Water then Lightning: a bigger hit that chains. | A foe marked by one element is hit by its partner. The hit gains a share, and part of it jumps to the other foes. The mark is used up. | Conduction | Eau puis foudre\u00a0: un coup plus fort, qui se propage. | Un ennemi marqué par un élément reçoit son partenaire. Le coup gagne une part, et une partie passe aux autres ennemis. La marque est consommée. |
| shatter | Shatter | Fire and Ice: a bigger hit, and its guard breaks. | A foe marked by Fire or Ice is hit by the other. The hit gains a share and the foe’s guard breaks. The mark is used up. | Éclatement | Feu et glace\u00a0: un coup plus fort, la garde brisée. | Un ennemi marqué par le feu ou la glace reçoit l’autre. Le coup gagne une part et la garde de l’ennemi se brise. La marque est consommée. |
| firestorm | Firestorm | Fire and Wind: a bigger hit that spreads. | The partner element lands in the same round or the next. The hit gains a share and half of it splashes to every other foe. | Tempête de feu | Feu et vent\u00a0: un coup plus fort qui s’étend. | L’élément partenaire arrive dans la même manche ou la suivante. Le coup gagne une part, et la moitié éclabousse tous les autres ennemis. |
| freeze | Freeze | Water and Ice: the foe loses a turn. | The partner element lands in time and the foe is stunned for a turn. A boss or a foe in phases resists. | Gel | Eau et glace\u00a0: l’ennemi perd un tour. | L’élément partenaire arrive à temps et l’ennemi est étourdi un tour. Un boss ou un ennemi à phases y résiste. |
| sandblast | Sandblast | Earth and Wind: the foe hits less. | The partner element lands in time and the foe is weakened for a couple of turns. | Tempête de sable | Terre et vent\u00a0: l’ennemi frappe moins fort. | L’élément partenaire arrive à temps et l’ennemi est affaibli pendant deux tours. |
| eclipse | Eclipse | Light and Void: a much bigger hit. | The partner element lands in time and the hit doubles. The mark is used up. | Éclipse | Lumière et vide\u00a0: un coup bien plus fort. | L’élément partenaire arrive à temps et le coup double. La marque est consommée. |

## 3. Your effects

| id | EN name | line | detail | FR name | ligne | détail |
|---|---|---|---|---|---|---|
| momentum | Momentum | Each hit builds it; full, a sure critical. | Every hit you land adds one, spells too. When it is full, the next strike is a sure critical and Momentum falls to nothing. A blow that hurts you takes one away. | Élan | Chaque coup le fait monter\u00a0; plein, un critique sûr. | Chaque coup que vous portez en ajoute un, les sorts aussi. Quand il est plein, le prochain coup est un critique sûr et l’Élan retombe à zéro. Un coup qui vous blesse en retire un. |
| block | Block | Stops the next blow, then is used up. | Subtracted from the next blow that reaches this fighter, doubled against a blow an enemy has announced. It lasts until the party’s next roll. | Blocage | Arrête le prochain coup, puis s’épuise. | Retiré du prochain coup qui atteint ce combattant, doublé contre un coup annoncé par un ennemi. Il dure jusqu’au prochain lancer du groupe. |
| parry | Parry | A guard set on a blow counts more. | A Defend face set on a foe’s blow counts for more against that blow only. If it stops the blow whole, the foe takes part of it back. | Parade | Une garde posée sur un coup compte plus. | Une face de défense posée sur le coup d’un ennemi compte davantage contre ce coup seulement. Si elle l’arrête entièrement, l’ennemi en subit une partie en retour. |
| armour_meter | Armour meter | Your armour soaks blows before health. | In the Tower it fills from armour and from the round’s block. Each blow drains the meter first. It lasts the whole fight. | Jauge d’armure | L’armure absorbe les coups avant la santé. | Dans la Tour, elle se remplit avec l’armure et le blocage de la manche. Chaque coup vide d’abord la jauge. Elle dure tout le combat. |
| warding_knot | Warding Knot | Cancels the first blow that would hurt. | A charm. The first blow of the fight that would still hurt the hero is cancelled. One use a fight. | Nœud protecteur | Annule le premier coup qui ferait mal. | Un charme. Le premier coup du combat qui blesserait encore le héros est annulé. Une fois par combat. |
| iron_skin | Iron Skin | A little armour for the fight. | A charm. It adds one armour for the whole fight. | Peau de fer | Un peu d’armure pour le combat. | Un charme. Il ajoute un point d’armure pour tout le combat. |

## 4. The callings’ gauges

| id | EN name | line | detail | FR name | ligne | détail |
|---|---|---|---|---|---|---|
| fury | Fury | Fills as you hit. Full, the next blow is huge. | The Carver. It fills as damaging faces land, and when a foe’s blow gets through. When it is full, the next damaging face is a heavy blow and Fury empties. It lasts the fight. | Fureur | Monte à chaque coup. Pleine, le prochain est énorme. | Le Graveur. Elle monte quand une face qui frappe est jouée, et quand le coup d’un ennemi passe. Pleine, la prochaine face qui frappe est un coup lourd et la Fureur se vide. Elle dure le combat. |
| edge | Edge | Fills as you strike. Full, two sure crits. | The Inker. Every blow strikes twice. Edge fills as strikes land. When it is full, both hits of the next strike are sure critical hits and Edge empties. | Fil | Monte à chaque frappe. Plein, deux critiques sûrs. | L’Encreur. Chaque coup frappe deux fois. Le Fil monte à chaque frappe. Plein, les deux touches de la prochaine frappe sont des critiques sûrs et le Fil se vide. |
| aim | Aim | Fills as you strike. Full, a Called Shot. | The Tracker. You see the die’s next face. Aim fills as strikes land. When it is full, the next strike is a Called Shot that pierces armour. One strike too many scatters it. | Visée | Monte à chaque frappe. Pleine, un tir visé. | Le Pisteur. Vous voyez la prochaine face du dé. La Visée monte à chaque frappe. Pleine, la prochaine frappe est un tir visé qui perce l’armure. Une frappe de trop la disperse. |
| ink | Ink | Mana faces fill it. Spells spend it. | The Drawer. A mana face pours ink into the pool as it lands, even on a reroll. Spells are cast from it between rolls. Ink past the top is lost. | Encre | Les faces de mana la remplissent. Les sorts la dépensent. | Le Dessinateur. Une face de mana verse de l’encre dans la réserve dès qu’elle tombe, même relancée. Les sorts se lancent avec elle entre deux lancers. L’encre au-delà du plafond est perdue. |
| brittle_page | Brittle Page | A frozen foe takes more from you. | The Drawer’s passive. A foe frozen by Chill takes more damage from your hits and spells. | Page cassante | Un ennemi gelé subit plus de vos coups. | Passif du Dessinateur. Un ennemi gelé par le Froid subit plus de dégâts de vos coups et de vos sorts. |
| watchfire | Watchfire | Heals past full feed a fire that soaks blows. | The Kindler. Healing past full feeds the fire. The fire soaks foes’ blows, and at the end of the round what is left burns the foe. | Feu de veille | Un soin en trop nourrit un feu qui absorbe les coups. | L’Attiseur. Le soin au-delà du maximum nourrit le feu. Le feu absorbe les coups des ennemis, et à la fin de la manche ce qui reste brûle l’ennemi. |

## 5. The oaths (the clans’ marks)

Gain and cost lines are in `docs/proposals/oaths-v2-words.md`. One entry each,
for the glossary:

| id | EN name | line | detail | FR name | ligne | détail |
|---|---|---|---|---|---|---|
| oath_dominion | Dominion’s oath | Hit harder, roll less. | Attacks and skills hit harder. You get one roll fewer each round. It grows after the guardians of floors {a} and {b}. | Serment du Domaine | Frappez plus fort, lancez moins. | Les attaques et les compétences frappent plus fort. Vous avez un lancer de moins par manche. Il grandit après les gardiens des étages {a} et {b}. |
| oath_vigil | Vigil’s oath | Heal each round, hit less. | You heal a little as each round opens. Your hits deal less. It grows after the guardians of floors {a} and {b}. | Serment de la Veille | Soin à chaque manche, coups moins forts. | Vous vous soignez un peu à chaque début de manche. Vos coups infligent moins. Il grandit après les gardiens des étages {a} et {b}. |
| oath_compact | Compact’s oath: Riposte | What you block, you strike back with. | A share of what blocks, parries and armour stop is stored. It is added to your next hit that lands. Your hits deal less. | Serment du Pacte\u00a0: Riposte | Ce que vous bloquez, vous le rendez. | Une part de ce que le blocage, la parade et l’armure arrêtent est mise en réserve. Elle s’ajoute à votre prochain coup qui porte. Vos coups infligent moins. |
| oath_mire | Mire’s oath | Your hits poison, you start poisoned. | Each hit you land adds poison to the foe, up to a cap. Each fight opens with poison on you. | Serment des Cours | Vos coups empoisonnent, vous commencez empoisonné. | Chaque coup que vous portez ajoute du poison à l’ennemi, jusqu’à un plafond. Chaque combat commence avec du poison sur vous. |
| oath_crows | Crows’ oath | Momentum builds fast, then breaks. | Momentum builds twice as fast and survives the first hits you take each fight. After those, a hit empties it. | Serment des Corneilles | L’Élan monte vite, puis se brise. | L’Élan monte deux fois plus vite et survit aux premiers coups reçus à chaque combat. Ensuite, un coup le vide. |

## 6. The sky and the storms

| id | EN name | line | detail | FR name | ligne | détail |
|---|---|---|---|---|---|---|
| sky_rain | Rain | You heal more. Fire burns less. | Healing is stronger. Fire, burns included, is weaker, and Charge stuns one stack sooner. It holds for its stretch of floors. | Pluie | Vous soignez plus. Le feu brûle moins. | Les soins sont plus forts. Le feu, brûlure comprise, est plus faible, et la Charge étourdit un cumul plus tôt. Elle dure toute sa série d’étages. |
| sky_fog | Fog | Foes hit a little less, but are hidden. | Foes’ blows are a little weaker. Their intentions are hidden, and a keen enough eye reads through. | Brouillard | Les ennemis frappent un peu moins, mais cachés. | Les coups des ennemis sont un peu plus faibles. Leurs intentions sont cachées, et un œil assez vif les perce. |
| sky_dust | Dust | You hit harder, so do they. | Your strikes are stronger. Foes’ blows are stronger too, a little less. | Poussière | Vous frappez plus fort, eux aussi. | Vos frappes sont plus fortes. Les coups des ennemis le sont aussi, un peu moins. |
| sky_ash | Ash | You hit harder, but heal less. | Your strikes are stronger. Your healing is weaker. | Cendre | Vous frappez plus fort, mais soignez moins. | Vos frappes sont plus fortes. Vos soins sont plus faibles. |
| sky_snow | Snow | Foes hit less, you hit less, Chill is quick. | Foes’ blows and your strikes are weaker. Chill freezes one stack sooner. | Neige | Les ennemis frappent moins, vous aussi. Le Froid va vite. | Les coups des ennemis et vos frappes sont plus faibles. Le Froid gèle un cumul plus tôt. |
| storm_thunder | Thunderstorm | A bolt falls on one side each round. | Lightning is stronger, Fire weaker, for both sides. It falls on one side, and each storm round one fighter there loses health, never to the last point. It plays rounds two to four. | Orage | La foudre tombe sur un camp à chaque manche. | La foudre est plus forte, le feu plus faible, pour les deux camps. Elle tombe sur un camp\u00a0; chaque manche d’orage, un combattant de ce camp perd de la santé, jamais jusqu’au dernier point. Il dure de la deuxième à la quatrième manche. |
| storm_sand | Sandstorm | Everyone loses health, nobody sees well. | Wind and Fire are stronger, Water weaker, for both sides, and Perception drops. Every fighter loses a little health each storm round, never to the last point. | Tempête de sable | Tous perdent de la santé, personne ne voit bien. | Le vent et le feu sont plus forts, l’eau plus faible, pour les deux camps, et la Perception baisse. Chaque combattant perd un peu de santé à chaque manche de tempête, jamais jusqu’au dernier point. |

## 7. The ground (told before the fight)

| id | EN name | line | detail | FR name | ligne | détail |
|---|---|---|---|---|---|---|
| ground_ambush | Ambush | Foes strike first, unseen. | The foes strike before your first roll. Their intentions cannot be read in the opening round. It pays more spoils. | Embuscade | Les ennemis frappent d’abord, sans être vus. | Les ennemis frappent avant votre premier lancer. Leurs intentions sont illisibles lors de la première manche. Elle rapporte plus de butin. |
| ground_dark | Dark | Foes’ moves are hard to read. | Every warning about a foe’s next blow tells less. A keen enough eye sees through. It pays more spoils. | Obscurité | Les coups des ennemis sont difficiles à lire. | Chaque avertissement sur le prochain coup d’un ennemi en dit moins. Un œil assez vif voit à travers. Elle rapporte plus de butin. |
| ground_cramped | Cramped | Only two foes act each round. | When three foes or more stand, only two act each round. The others wait their turn. It pays more spoils. | À l’étroit | Seuls deux ennemis agissent par manche. | Quand trois ennemis ou plus sont là, seuls deux agissent par manche. Les autres attendent leur tour. Cela rapporte plus de butin. |
| ground_high | High ground | Your guard blocks more. | Every Defend face blocks more. | Hauteur | Votre garde bloque davantage. | Chaque face de défense bloque davantage. |
| ground_shrine | Shrine | Healing heals more. | Every Heal face and every potion heals more. | Sanctuaire | Les soins soignent davantage. | Chaque face de soin et chaque potion soignent davantage. |

## 8. The foes

| id | EN name | line | detail | FR name | ligne | détail |
|---|---|---|---|---|---|---|
| windup | Winding up | Its next blow lands much harder. | The foe prepares. Its next turn’s blow lands much harder. A big enough hit, a stun, or an element it is weak to breaks the wind-up: the blow is lost and the foe loses its next turn (staggered). | Coup préparé | Son prochain coup sera bien plus fort. | L’ennemi se prépare. Le coup de son prochain tour sera bien plus fort. Un coup assez gros, un étourdissement ou un élément auquel il est faible casse la préparation\u00a0: le coup est perdu et l’ennemi perd son prochain tour (il chancelle). |
| guard | Guard | It soaks your hits until its next turn. | The foe blocks as much as it deals. It soaks your hits and wears down. Piercing blows ignore it, and a Shatter breaks it. | Garde | Elle absorbe vos coups jusqu’à son prochain tour. | L’ennemi bloque autant qu’il inflige. Elle absorbe vos coups et s’use. Les coups perçants l’ignorent, et un Éclatement la brise. |
| rally | Rally | It and its pack hit harder. | The foe and the living members of its pack hit harder, up to twice, for the rest of the fight. | Ralliement | Lui et sa meute frappent plus fort. | L’ennemi et les membres vivants de sa meute frappent plus fort, jusqu’à deux fois, pour le reste du combat. |
| tamper | Tampering | It meddles with your dice. | A foe may make your best die reroll next round (Hex), blank your skill faces next round (Silence), turn a face into a Pain face for the rest of the fight (Curse), or send your best blow back (Mirror). Reuse the game’s own `tamper_*_desc` texts for the details of each. | Maléfice | Il touche à vos dés. | Un ennemi peut relancer votre meilleur dé à la prochaine manche (Maléfice), rendre vos faces de compétence vides à la prochaine manche (Silence), changer une face en face de douleur jusqu’à la fin du combat (Malédiction), ou vous renvoyer votre meilleur coup (Miroir). |
| venomous | Venomous | Its blows poison. | Its plain attacks poison you for a couple of turns. | Venimeux | Ses coups empoisonnent. | Ses attaques simples vous empoisonnent pendant quelques tours. |
| armoured | Armoured | Your Attack faces hit it less. | Your Attack faces deal a little less to it. Skill faces go through whole. | Cuirassé | Vos faces d’attaque le touchent moins. | Vos faces d’attaque lui infligent un peu moins. Les faces de compétence passent entièrement. |
| skittish | Skittish | Runs when weak, taking loot with it. | When badly hurt it may flee after your action, leaving only part of its spoils. | Craintif | Il fuit quand il faiblit, avec une part du butin. | Très blessé, il peut fuir après votre action, en ne laissant qu’une part de son butin. |
| frenzied | Frenzied | Hits much harder when hurt. | When hurt, its blows hit much harder. | Frénétique | Il frappe bien plus fort blessé. | Blessé, ses coups frappent bien plus fort. |
| pack_leader | Pack Leader | It strengthens its pack while it stands. | It has more health. While it stands, the other living members of its pack hit harder. When it falls, they may flee. | Chef de meute | Il renforce sa meute tant qu’il tient. | Il a plus de santé. Tant qu’il tient, les autres membres vivants de sa meute frappent plus fort. S’il tombe, ils peuvent fuir. |
| squad_roles | Healer, Guard, Striker | Some pack members have a job. | A Healer heals its hurt packmates. A Guard cuts your hits on the others while it stands. A Striker hits hard but is frail. | Soigneur, Garde, Frappeur | Certains membres de la meute ont un rôle. | Un Soigneur soigne ses camarades blessés. Un Garde réduit vos coups sur les autres tant qu’il tient. Un Frappeur frappe fort mais résiste peu. |
| responses | Counter, Press, Hunt | A foe’s answer to how you play (Tower only). | A foe may counter after a heavy blow, press when you all defend, or hunt whoever healed most. Counter and press do not stack. | Riposte, Pression, Chasse | La réponse d’un ennemi à votre façon de jouer. | Un ennemi peut riposter après un gros coup, presser quand vous défendez tous, ou chasser celui qui a le plus soigné. La riposte et la pression ne se cumulent pas. |
| elite | Elite | A stronger foe. | A lone foe with more health and a harder hit. It shows on the map and on the flag. | Élite | Un ennemi plus fort. | Un ennemi seul, avec plus de santé et des coups plus durs. Elle se voit sur la carte et sur le drapeau. |
| boss_phase | Phase | A boss changes when hurt. | At set health marks a boss changes once. It hits harder from then on, and some phases cleanse and heal it. | Phase | Un boss change quand il est blessé. | À certains seuils de santé, un boss change une fois. Il frappe plus fort ensuite, et certaines phases le purgent et le soignent. |
| kind_beast | Beast | It tires in long fights. | After a few rounds its blows lose a little each round, down to a floor. | Bête | Elle se fatigue dans les longs combats. | Après quelques manches, ses coups perdent un peu à chaque manche, jusqu’à un plancher. |
| kind_undead | Undead | It crumbles in long fights. | After a few rounds it loses a little health each round, never the last point. | Mort-vivant | Il s’effrite dans les longs combats. | Après quelques manches, il perd un peu de santé à chaque manche, jamais le dernier point. |
| tide | The Tide | Long fights get deadlier for all. | After many rounds, your blows and the foes’ grow each round. A boss fight turns enraged. | La Marée | Les longs combats deviennent plus mortels. | Après de nombreuses manches, vos coups et ceux des ennemis grandissent à chaque manche. Un combat de boss s’enrage. |
| execute | Execute | A weak foe falls at once. | A foe that is not a boss falls when a blow leaves it almost dead. | Coup de grâce | Un ennemi faible tombe d’un coup. | Un ennemi qui n’est pas un boss tombe quand un coup le laisse presque mort. |

## Core's answers (applied)

- Poison: one at a time, a new one replaces the old; only the Mire's oath adds to it (Tower, Descent).
- "Rime" is internal: the entry is **Brittle Page** / « Page cassante ». The Drawer's other passives (Hoar Nib / « Plume de givre », Splintered Rule / « Règle brisée », The Last Spell / « Le dernier sort ») are skills, left out.
- Bastion's arts and Flurry live in the Fury and Edge details; the Trail in Aim's.
- Tamper names are the game's (Hex / « Maléfice », Silence, Curse / « Malédiction », Mirror / « Miroir »): reuse the `tamper_*_desc` texts.
- Out of the glossary (the hero fights alone): duo techniques, specialisations, the story warrior's Fury, the Ash Well, old weather factors and storm extras, the places' rules, Penitents. Counter, Press and Hunt are Tower only.

## Hero versions (second person, for the "You" panel; no figure)

Key `glossary_<id>_you`. The panel shows the figure beside the name.

| id | EN | FR |
|---|---|---|
| poison | You lose health at the start of your turn. | Vous perdez de la santé au début de votre tour. |
| burn | You take fire damage at the start of your turn. | Vous subissez des dégâts de feu au début de votre tour. |
| stun | You lose your next turn. | Vous perdez votre prochain tour. |
| weaken | Your hits deal less damage. | Vos coups infligent moins de dégâts. |
| frozen | You are frozen: you lose your next turn. | Vous êtes gelé : vous perdez votre prochain tour. |
| chill | Your hits weaken; enough Chill freezes you. | Vos coups faiblissent ; assez de Froid vous gèle. |
| charge | Enough Charge shocks you: you lose a turn. | Assez de Charge vous électrise : vous perdez un tour. |
| shocked | A Charge went off: you lose your next turn. | Une Charge s’est déchargée : vous perdez votre prochain tour. |

(« Vous êtes gelé » agrees with a man; if the hero can be a woman, use « Le gel vous prend : vous perdez votre prochain tour. ». Recommended: the second, no agreement.)
