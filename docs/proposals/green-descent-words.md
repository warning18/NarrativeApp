# Green Descent words (issues #1760 and #1761)

Words only: EN and FR, no key renamed. New keys are named in the tables and
sit next to the existing `descent_*` strings. Figures are `{n}` slots, filled
from the constants in `lib/data/tower/descent_stops.dart` (never typed into
the text). French: NBSP before `: ; ! ? %` and inside « », « vous », curly ’.
The page shows no health, so each *outcome* line states the health change.

## A. #1760: Tower wording a descent still shows

When `run.isDescent`, the screen reads the `descent_*` key in the second
column in place of the Tower key. Where a `descent_*` key already exists it is
reused. Everything else is a new key.

| Tower key (today) | Descent key | EN | FR |
|---|---|---|---|
| `tower_name` (hero choice title, start) | `descent_title` (exists) | The Green Descent | La Descente verte |
| `tower_hint_people` ("Who climbs the Tower?") | `descent_hint_people` | Who goes down? | Qui descend\u00a0? |
| `tower_climb` (hero and heat buttons) | `descent_go` (exists) | Go down | Descendre |
| `tower_heat_plain` | `descent_heat_plain` | The plain descent | La descente simple |
| `tower_heat_plain_line` | `descent_heat_plain_line` | Today’s descent, as the green made it. | La descente du jour, telle que la verdure l’a faite. |
| `tower_heat_locked` | `descent_heat_locked` | Reach the bottom at {heat} to open | Atteignez le fond à {heat} pour ouvrir |
| `tower_carte_locked` | `descent_carte_locked` | Win the Descent at {heat} to open this. | Gagnez la Descente à {heat} pour l’ouvrir. |
| `tower_heat_flame_line` | `descent_heat_flame_line` | You recover less after a depth, and Elites turn up more often in the lower depths. | Vous récupérez moins après une profondeur, et les Élites se montrent plus souvent dans les profondeurs basses. |
| `tower_heat_pyre_line` | `descent_heat_pyre_line` | Some depths give nothing now, and foes are tougher below. | Certaines profondeurs ne donnent plus rien, et les adversaires sont plus coriaces en bas. |
| `tower_heat_ash_line` | `descent_heat_ash_line` | The lower depths are fiercer still, and a gift turns the rival clans harder against you. | Les profondeurs basses sont plus féroces encore, et un don braque plus fort les clans rivaux contre vous. |
| `tower_carte_best`, `tower_best` | `descent_best` | Best depth {n} | Meilleure profondeur {n} |
| `tower_runs_line` | `descent_runs_line` | {r} descents, {w} won | {r} descentes, {w} victoires |
| `tower_cleared` (every reward table) | `descent_cleared` | Depth {n} cleared | Profondeur {n} franchie |
| `tower_next_loot` | `descent_next_loot` | Next loot: depth {n} | Prochain butin\u00a0: profondeur {n} |
| `tower_fight_ground` | `descent_fight_ground` | The Green Descent · depth {n} | La Descente verte · profondeur {n} |
| `tower_merchant_body` | `descent_merchant_body` | Salves, potions, the odd boon: laid on a root, for coins. Nothing here leaves the Descent. | Onguents, potions, parfois une faveur\u00a0: posés sur une racine, contre des pièces. Rien ici ne quitte la Descente. |
| `tower_merchant_leave` | `descent_merchant_leave` | Back to the way down | Retour au chemin |
| `tower_place_lost` (placing a skill) | `descent_place_lost` | {what} is lost for the rest of the descent. | Vous perdez {what} pour le reste de la descente. |
| `tower_gift_health` | `descent_gift_health` | More health for the rest of the descent. | Plus de santé pour le reste de la descente. |
| `tower_recap_place` | `descent_recap_place` | Depth {floor} · round {round} | Profondeur {floor} · tour {round} |
| `tower_recap_floor` | `descent_recap_floor` | Depth {floor} | Profondeur {floor} |
| `tower_end_floors` (end tally) | `descent_end_depths` | Depths | Profondeurs |
| `tower_death` (end screen) | `descent_death` | The green keeps what you could not carry. You reached depth {n}. | La verdure garde ce que vous n’avez pu porter. Vous avez atteint la profondeur {n}. |
| `tower_victory` | `descent_victory` | The Heart. Nothing below it, and the whole way down behind you. | Le Cœur. Rien en dessous, et toute la descente derrière vous. |
| `tower_left` | `descent_left` | You left the Descent at depth {n}. | Vous avez quitté la Descente à la profondeur {n}. |
| `tower_climb_again` | `descent_again_other` | Go down again, other hero | Redescendre, autre héros |
| `tower_climb_same` | `descent_again_same` | Go down again, same hero | Redescendre, même héros |
| `tower_continue` | `descent_continue` | Continue the descent | Reprendre la descente |
| `tower_leave` | `descent_leave` | Leave the Descent | Quitter la Descente |
| `tower_leave_confirm` | `descent_leave_confirm` | Leave the Descent? It ends and earns its marks. | Quitter la Descente\u00a0? Elle s’arrête et rapporte ses marques. |
| `tower_no_retreat` | `descent_no_retreat` | No retreat in the Descent. | Pas de retraite dans la Descente. |

Notes:
- `bestDepth` is saved but not shown: `descent_best` is where it appears
  (end screen, marks, heat card), as the Tower shows `tower_best`.
- `tower_end_floors`, `tower_recap_*` and `tower_death`/`victory` are the
  lines of the end screen and recap; the Tower's own `tower_death_*` jokes
  (about the stair) are not shown in a descent and need no copy.
- Tower-only texts (oaths, perks, Bargain brokers' "for the climb") are not
  listed: UX to tell me if a descent shows them and I will word them.

## B. #1761: what a choice does, and what happened

Each choice gets an **effect** line (shown under the button, before the
choice) and, where the flavour result does not say it, an **outcome** line
(shown after, in plain words, with the health change). Keys:
`descent_<stop>_effect_<n>` and `descent_<stop>_outcome_<n>` (or
`_outcome_pass_<n>` / `_outcome_fail_<n>` after a check). The existing result
lines stay as the flavour. Slots: `{n}` = a percentage or a count read from
the data; a check names its ability and never shows the target number.

| Stop | Choice | Effect (EN / FR) | Outcome (EN / FR) |
|---|---|---|---|
| Rest | 0 Rest | Heals {n}% of your health. / Rend {n}\u00a0% de votre santé. | You heal {n}%. / Vous récupérez {n}\u00a0% de santé. |
| Rest | 1 Train | +1 to a stat of your calling. / +1 à une caractéristique de votre vocation. | +1 {stat}. / +1 {stat}. |
| Market | 0 Go in | Opens the merchant. / Ouvre le marchand. | (the merchant) |
| Cache | 0 Open it | Its spoils, no fight. / Son butin, sans combat. | (the spoils table) |
| Lost path | 0 Go on | Switches to another branch of this depth. / Vous fait changer de branche à cette profondeur. | You are on another branch. / Vous voilà sur une autre branche. |
| Lost path | 1 Go back | Moves on, and costs {n}% of your health. / Vous fait avancer, et coûte {n}\u00a0% de votre santé. | You lose {n}% health. / Vous perdez {n}\u00a0% de santé. |
| Collapsing floor | 0 Leap | A Dexterity check: pass and you go on; fail and you fall a depth, hurt. / Une épreuve de Dextérité\u00a0: réussie, vous avancez\u00a0; ratée, vous tombez d’une profondeur, blessé. | pass: Nothing lost. / You fall a depth and lose {n}% health. / Rien de perdu. / Vous tombez d’une profondeur et perdez {n}\u00a0% de santé. |
| Collapsing floor | 1 Let it fall | You fall a depth and lose {n}% of your health. / Vous tombez d’une profondeur et perdez {n}\u00a0% de santé. | You lose {n}% health. / Vous perdez {n}\u00a0% de santé. |
| Inscription | 0 Read it | A test of Intelligence. / Une épreuve d’Intelligence. | pass: You learn something: +1 {stat}. / Vous apprenez quelque chose\u00a0: +1 {stat}. (fail: only the flavour line until #1757; the Hex line is held) |
| Inscription | 1 Leave it | Nothing happens. / Rien ne se passe. | Nothing changes. / Rien ne change. |
| Fig fruit | 0 Eat it | It may feed you. / Il peut vous nourrir. | fed: You heal {n}%. / Vous récupérez {n}\u00a0% de santé. (hexed: flavour only until #1757) |
| Fig fruit | 1 Wrap it | +1 potion. / +1 potion. | You keep 1 potion. / Vous gardez 1 potion. |
| Fig fruit | 2 Pass | Nothing happens. / Rien ne se passe. | Nothing changes. / Rien ne change. |
| Rope bridge | 0 Cross | A Dexterity check: pass and nothing is lost; fail and you lose {n}% of your health. / Une épreuve de Dextérité\u00a0: réussie, rien n’est perdu\u00a0; ratée, vous perdez {n}\u00a0% de santé. | pass: Nothing lost. / You lose {n}% health. / Rien de perdu. / Vous perdez {n}\u00a0% de santé. |
| Rope bridge | 1 Another branch | Back to another way down; no cost. / Retour vers un autre chemin\u00a0; sans coût. | You are on another branch. / Vous voilà sur une autre branche. |
| Beast’s den | 0 Spare it | A potion waits on the next depth. / Une potion vous attend à la profondeur suivante. | A potion waits below. / Une potion vous attend plus bas. |
| Beast’s den | 1 Take the hoard | {n} coins, then the mother’s fight. / {n} pièces, puis le combat contre la mère. | You take {n} coins; the mother comes. / Vous prenez {n} pièces\u00a0; la mère arrive. |
| Hunters’ camp | 0 Trade | A small shop opens at once. / Une petite échoppe s’ouvre aussitôt. | A trader sets out his goods. / Un marchand étale ses articles. |
| Hunters’ camp | 1 Take what you can | {n} potions, then their owners’ fight. / {n} potions, puis le combat contre leurs propriétaires. | You take {n} potions; their owners come. / Vous prenez {n} potions\u00a0; leurs propriétaires arrivent. |
| Mirror pool | 0 Drink | Heals {n}% of your health. / Rend {n}\u00a0% de votre santé. | You heal {n}%. / Vous récupérez {n}\u00a0% de santé. |
| Mirror pool | 1 Speak to it | A Bargain is offered at once. / Un marché vous est proposé aussitôt. | Someone names a price. / Quelqu’un annonce un prix. |
| Mirror pool | 2 Walk away | Nothing happens. / Rien ne se passe. | Nothing changes. / Rien ne change. |
| Seed | 0 Plant it | {n} coins, {d} depths below. / {n} pièces, {d} profondeurs plus bas. | You will find {n} coins, {d} depths down. / Vous trouverez {n} pièces, {d} profondeurs plus bas. |
| Seed | 1 Keep it | 1 antidote. / 1 antidote. | You keep 1 antidote. / Vous gardez 1 antidote. |
| Last diary | 0 Read the last page | Heals {n}% of your health. / Rend {n}\u00a0% de votre santé. | You heal {n}%. / Vous récupérez {n}\u00a0% de santé. |
| Last diary | 1 Take the book | {n} coins, sold below. / {n} pièces, vendu plus bas. | You gain {n} coins. / Vous gagnez {n} pièces. |

Mystery: the pool’s terms are not written on the page; the Bargain screen
that opens at once names them. The fig fruit says "it may feed you".

To confirm with Core before UX wires it (I did not guess):
1. Collapse choice 1 and lost-path choice 1 are read from code as −5%;
   collapse 0 failing is −10% and the drop; bridge fail −15%.
2. The check abilities are Dexterity (collapse, bridge) and Intelligence
   (inscription). If a stop's check is a different ability, only the effect
   line changes.
3. The "+{n} potions" count at the hunters’ camp is 2 in the code; the slot
   reads it, the text never types it.

Note: in the outcome column, the pass line comes first and the fail line second
(`_outcome_pass_n` / `_outcome_fail_n`; same for fig fruit fed / hexed). The
French lines carry no "réussite\u00a0:" / "échec\u00a0:" label: the result says it.
Calling words stay « vocation », as the Tower's screens say today.

Core confirmed all three points (on main b0dfa2b26). One condition: a Hex in
the Descent does nothing today (#1757). The two lines saying "You are Hexed:
the next foes are tougher" (inscription fail, fig fruit hexed) and the effect
lines that mention a Hex must ship only after #1757 is fixed; until then UX
leaves them out or uses "A Hex is marked." with no promise.

## C. Closed-app lines that say "climb" (436)

| Tower key | Descent key | EN | FR |
|---|---|---|---|
| `tower_fight_resumed_last` | `descent_fight_resumed_last` | The app was closed again: the fight starts over, with the same dice. One more close, and the descent is lost. | L’application a encore été fermée\u00a0: le combat recommence, avec les mêmes dés. Une fermeture de plus, et la descente est perdue. |
| `tower_fight_closed_third` | `descent_fight_closed_third` | The app was closed mid-fight a third time: the fight is lost, and the descent ends. | L’application a été fermée en plein combat une troisième fois\u00a0: le combat est perdu et la descente s’achève. |

`tower_fight_resumed` (first close) names no climb and needs no copy.

## D. Merchant, trade and Bargain texts (the real screens)

Section A already had the merchant body and leave button; here they are in
full, with every Bargain and market line that names the stair, a floor or the
climb. Keys read `<key>_descent` when `run.isDescent` (the camp’s "Trade" and
the pool’s "Speak to it" open these same screens).

| Tower key | Descent EN | Descent FR |
|---|---|---|
| `tower_merchant_title` | The Root-Chandler | Le Marchand de lumière (FR keeps its text: no stair) |
| `tower_merchant_body` | Salves, potions, the odd boon: by candlelight, for coins. Nothing here leaves the Descent. | Onguents, potions, parfois une faveur\u00a0: à la chandelle, contre des pièces. Rien ne quitte la Descente. |
| `tower_merchant_leave` | Back to the way down | Retour au chemin |
| `tower_market_smith_later` | Closed until depth {n} | Fermé jusqu’à la profondeur {n} |
| `tower_bargain_broker_body` | A Crow factor with a ladle and a long ledger. He prices blood by the cup and swears it is the only honest coin on the way down.\nPrice: {cost}. In return: {gain}. | Un facteur des Corneilles de Sel, une louche à la main, un long registre sous le bras. Il compte le sang à la coupe et jure que c’est la seule monnaie honnête du chemin vers le bas.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}. |
| `tower_bargain_broker_cost_text` | {n} less maximum health, for the descent | {n} de santé maximale en moins, pour la descente |
| `tower_bargain_croupier_gain_text` | +1 {stat}, for the descent | +1 {stat}, pour la descente |
| `tower_bargain_courtier_body` | A courtier of the Mire waits on the landing, perfectly polite. He will lend you strength now, and write down, in a very fine hand, what the way down will want back.\nPrice: {cost}. In return: {gain}. | Un courtisan des Cours du Marais attend sur le palier, d’une politesse parfaite. Il vous prête de la force dès maintenant et note, d’une écriture très fine, ce que le chemin voudra en retour.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}. |
| `tower_bargain_courtier_gain_text` | {n} more maximum health, for the descent | {n} de santé maximale en plus, pour la descente |
| `tower_bargain_courtier_cost_text` | a Hex on the next depth: its foes grow stronger | un mauvais sort sur la profondeur suivante\u00a0: ses adversaires se renforcent |
| `tower_bargain_body` | He enters some of your health in his ledger, and a point where you strike, until the descent ends. | Il inscrit dans son registre un peu de votre santé, et un point là où vous frappez, jusqu’à la fin de la descente. |
| `tower_bargain_gain_text` | +1 {stat}, for the descent | +1 {stat}, pour la descente |
| `tower_bargain_cost_text` | {n} less maximum health, for the descent | {n} de santé maximale en moins, pour la descente |

The Courtier’s Hex cost line stays held until #1757 (a Hex does nothing in a
Descent today). The Ember Sister, the Deaf Smith and the refuse lines name no
stair and need no copy.


## E. Corrections after the captures (451) and the 452 stops

The table above is the corrected version: no "+" after a verb ("+1 {stat}" stays), no note to myself in the pool’s line, the camp’s trade and the pool’s bargain open at once (452), and the inscription and fig effect lines say only what is true today (a test of Intelligence; it may feed you), with no Hex.

## F. Close-call line (437)

| Tower key | Descent key | EN | FR |
|---|---|---|---|
| `tower_close_boss` | `descent_close_boss` | {enemy} stood on {n} health. The green keeps its own. | {enemy} tenait sur {n} de santé. La verdure garde les siens. |

(The sibling line before it, "One more blow, and {enemy} fell…", names no
Tower and keeps its text.)

## G. Descent bosses and wardens (#1778)

The boss line prints under the boss's title on the floor page and in the
arrival panel. The arrival panel and the page say "Depth {n}", never "Floor".

| Key | EN | FR |
|---|---|---|
| `tower_boss_line_12` (Bone Terrace’s Keeper) | It keeps a shelf of Titan bone, and has counted you since the first step. | Il garde une terrasse d’os de Titan, et vous compte depuis le premier pas. |
| `tower_boss_line_24` (the Gardener) | He tends the roots where the way down ends, and asks only that you do not tread on them. | Il soigne les racines là où le chemin descendant s’arrête, et ne demande qu’une chose\u00a0: que vous ne les piétiniez pas. |
| `tower_arrival_floor` in a descent | Depth {n} | Profondeur {n} |
| `tower_arrival_warden_line` in a descent (shared) | A Warden bars the way down: a long, hard fight. | Un gardien barre la descente\u00a0: un combat long et rude. |
| warden, depth 6 (optional, in place of the shared line) | The moss has kept a door no longer there: a long, hard fight. | La mousse garde une porte qui n’est plus là\u00a0: un combat long et rude. |
| warden, depth 18 (optional) | Something very large is waking, a finger at a time: a long, hard fight. | Quelque chose de très grand s’éveille, un doigt à la fois\u00a0: un combat long et rude. |
| boss tag on the page ("FLOOR 24 · BOSS") | Depth 24 · Boss | Profondeur 24 · Boss |

Keys (new, read when `run.isDescent`): `descent_boss_line_12`,
`descent_boss_line_24`, `descent_arrival_floor`,
`descent_arrival_warden_line` (+ optional `_6`, `_18`). The Hex line of the
arrival panel stays held until #1757; if shown, "A Hex taken above makes this
depth’s foes stronger." / « Un mauvais sort pris plus haut rend les adversaires
de cette profondeur plus forts. »
