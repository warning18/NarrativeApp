# Vica coaches the Tower practice fight (EN + FR, a draft for the user)

The user's request (19 December 2026): *"Improve the tutorial using Vica the dog like in story mode."*
These are the coach bubbles of the practice fight (v2.10.380, `practice_*` keys), reworded so that
**Vica** speaks them. Keys, step order and targets stay; text only, plus the speaker (Core's 2.10.393).
Ships as v2.10.395, after the Ink/Lines wording (389).

## Her voice (checked in story mode)

- **In the tutorial she speaks in the first person, cheerfully**: "Woof! I'll be your guide…", "and so
  do I" (`tut_story_1`, `tut_character_2`). In the story she never talks: `companion_remarks.json` shows
  her by what she does (sits on your boot, tilts her ears, looks at you "with great patience", sneezes,
  wants the bread). So the practice bubbles are the tutorial's Vica: short, warm, a dog's eye view.
- **One "Woof!" at the start** of the first bubble and of the offer; the rest is plain, a dog-ism only
  where it is true to her (the cleric's fire is "warm", the merchant means "bread"). No baby talk.
- **Short:** one bubble on a phone, one to two sentences, 170 characters at most.
- **French:** « Wouf ! », « vous », no gendered agreement for the hero (« La face vous convient ? »),
  her own lines in the feminine only where she names herself (none do).
- **Rules and numbers are the fight's own**: the 5, the "twice a round", the floors 5 and 10, ×1.5 are
  Core's figures, unchanged. The Drawer's bubbles use Ink / Lines / First strokes (v2.10.384).

## What the code needs (Core, 2.10.393)

- **The speaker's name:** `practice_coach_name` becomes **Vica** (EN and FR), the same word as her
  companion name (`companions.json`, `vica`). The tutorial's own `tut_guide_default_name` stays what the
  player set.
- **Her portrait:** the dog sprite (`assets/visuals/companion/dog_companion_animations`, white with black
  patches, upright black ears) beside the bubble, as the tutorial guide has it. If the coach needs a
  field for her name or picture, that is Core's; I need nothing else.

## The bubbles, in step order

Steps 1 to 4 are the same for every calling (the Drawer's step 3 says "ink" instead of "mana").

### Shared opening (1 to 4)

| # | Key | EN | FR |
|---|---|---|---|
| 1 | `practice_intro` | Woof! Vica here. It is only practice: the dummy hits like a pup and nothing is kept. Come on, I will show you. | Wouf ! C’est Vica. Ce n’est qu’un entraînement : le mannequin tape comme un chiot et rien n’est gardé. Venez, je vous montre. |
| 2 | `practice_roll` | Roll your die. Go on, I will wait. | Lancez votre dé. Allez, je vous attends. |
| 3 | `practice_face` | That face is what you do this round: a strike, a guard, a heal, or mana. Tap the die and I will tell you what it does. | Cette face, c’est ce que vous faites ce tour : une frappe, une garde, un soin ou du mana. Touchez le dé et je vous dis ce qu’elle fait. |
| 4 | `practice_reroll` | Not the face you wanted? Reroll it, twice a round. Tap a die to keep it, and it stays put. Try one now! | Pas la face voulue ? Relancez-la, deux fois par tour. Touchez un dé pour le garder : il reste en place. Essayez ! |

*Drawer, step 3 (`practice_face`, the `_mage` copy):* That face is what you do this round: a strike, a guard, a heal, or ink. Tap the die and I will tell you what it does. / Cette face, c’est ce que vous faites ce tour : une frappe, une garde, un soin ou de l’encre. Touchez le dé et je vous dis ce qu’elle fait.

### Per calling: the meter (step 5), then the shared steps 6 and 7, then the calling's own, then its starters, then the close

Shared step 6 `practice_confirm`: Happy with it? Confirm: it plays, then the dummy answers. / La face vous convient ? Confirmez : elle se joue, puis le mannequin répond.

Shared step 7 `practice_intent`: Up there is the dummy: its health, and the blow it will answer with. Yours is just below. / En haut, le mannequin : sa santé, et le coup qu’il va rendre. La vôtre est juste en dessous.

#### Drawer (Ink, Lines)

| Step | Key | EN | FR |
|---|---|---|---|
| 5 | `practice_mage_meter` | That is your ink, the well every line draws from. An Ink face pours in the moment it lands, even on a reroll, and what poured stays. Reroll to fish for more! | Voilà votre encre, l’encrier où puise chaque trait. Une face d’encre s’y verse dès qu’elle tombe, même relancée, et ce qui est versé reste. Relancez pour en pêcher davantage ! |
| 8 | `practice_mage_spell` | Now draw a line, between rolls, before you confirm. Use the ink you poured! | Tirez un trait maintenant, entre deux jets, avant de confirmer. Servez-vous de l’encre versée ! |
| last | `practice_mage_starters` | Your first strokes, by the bar. Full Nib works from floor 1, Both Strokes from floor 5, Open Nib from floor 10. Tap (i) to read them. | Vos premiers traits, près de la jauge. Plume pleine dès l’étage 1, Deux traits dès l’étage 5, Plume ouverte dès l’étage 10. Touchez (i) pour les lire. |

#### Carver (warrior): Fury

| Step | Key | EN | FR |
|---|---|---|---|
| 5 | `practice_warrior_meter` | That is your Fury. Each striking face carves 1 the moment it lands, rerolls too, and a face you roll away keeps its notch. | Voilà votre Fureur. Chaque face qui frappe en grave 1 dès qu’elle tombe, relances comprises, et une face relancée garde son cran. |
| 8 | `practice_warrior_full` | Fill the Fury to 5: roll and reroll striking faces. You can do it! | Remplissez la Fureur jusqu’à 5 : lancez et relancez des faces qui frappent. Vous allez y arriver ! |
| 9 | `practice_warrior_strike` | At 5, your next damaging face is a heavy blow, and it spends all the Fury. Confirm it! | À 5, votre prochaine face de dégâts est un coup lourd, et elle dépense toute la Fureur. Confirmez-la ! |
| last | `practice_warrior_starters` | Your starters. Set Your Feet works from floor 1, True Edge from floor 5, Blood Price from floor 10. Your Bastion arts join the bar as you climb. | Vos départs. Prendre appui dès l’étage 1, Vrai tranchant dès l’étage 5, Prix du sang dès l’étage 10. Vos arts du Bastion rejoignent la jauge en montant. |

#### Inker (rogue): Edge

| Step | Key | EN | FR |
|---|---|---|---|
| 5 | `practice_rogue_meter` | That is your Edge. Each striking face adds 1 the moment it lands, rerolls too, and it carries from round to round. | Voilà votre Fil. Chaque face qui frappe ajoute 1 dès qu’elle tombe, relances comprises, et il passe d’un tour à l’autre. |
| 8 | `practice_rogue_full` | Fill the Edge to 5: roll and reroll striking faces. | Remplissez le Fil jusqu’à 5 : lancez et relancez des faces qui frappent. |
| 9 | `practice_rogue_strike` | At 5, your strike is an Edge strike: both hits of the Flurry are sure criticals, and the Edge is spent. Sneaky! | À 5, votre frappe est une frappe de Fil : les deux coups de la Rafale sont des critiques sûrs, et le Fil est dépensé. Sournois ! |
| last | `practice_rogue_starters` | Your starters. Quick Hands works from floor 1, Twist the Knife from floor 5, Low Blow from floor 10. Tap (i) to read them. | Vos départs. Mains lestes dès l’étage 1, Retourner la lame dès l’étage 5, Coup bas dès l’étage 10. Touchez (i) pour les lire. |

#### Kindler (cleric): Watchfire

| Step | Key | EN | FR |
|---|---|---|---|
| 5 | `practice_cleric_meter` | That is your Watchfire. A Mana face, or one that heals or gives mana, adds 1 fire when it lands, rerolls too. With Ember Ward, a Ward you roll away kindles it as well. | Voilà votre Feu de veille. Une face de mana, ou qui soigne ou donne du mana, ajoute 1 feu dès qu’elle tombe, relances comprises. Avec Garde de braise, une Garde relancée l’attise aussi. |
| 8 | `practice_cleric_burn` | The fire takes the dummy’s blow before you do, and when the round ends it burns the dummy with what is left. I like it: it is warm. | Le feu encaisse le coup du mannequin avant vous, et à la fin du tour il brûle le mannequin de ce qui reste. Je l’aime bien : il est chaud. |
| last | `practice_cleric_starters` | Your starters. Ember Ward works from floor 1, Bank the Coals from floor 5, Sanctuary from floor 10. Tap (i) to read them. | Vos départs. Garde de braise dès l’étage 1, Garder la braise dès l’étage 5, Sanctuaire dès l’étage 10. Touchez (i) pour les lire. |

#### Tracker (ranger): Aim

| Step | Key | EN | FR |
|---|---|---|---|
| 5 | `practice_ranger_meter` | That is your Aim. Each striking face adds 1 the moment it lands, rerolls too. With Steady Breath, a face that does not strike adds 1 as well, once a round. | Voilà votre Visée. Chaque face qui frappe ajoute 1 dès qu’elle tombe, relances comprises. Avec Souffle posé, une face qui ne frappe pas ajoute aussi 1, une fois par tour. |
| 8 | `practice_ranger_full` | Fill the Aim to 5: roll and reroll striking faces. | Remplissez la Visée jusqu’à 5 : lancez et relancez des faces qui frappent. |
| 9 | `practice_ranger_scatter` | Careful: at 5, a striking face that lands scatters all your Aim. The Trail shows your next face, and the bar warns you when a reroll would scatter it. | Attention : à 5, une face qui frappe en tombant disperse toute votre Visée. La Piste montre votre prochaine face, et la jauge vous prévient quand une relance la disperserait. |
| 10 | `practice_ranger_shot` | At 5, the strike you confirm is a Called Shot: ×1.5, and it pierces. At the top, confirm rather than reroll! | À 5, la frappe que vous confirmez est un Tir visé : ×1,5, et il perce. Au sommet, confirmez plutôt que de relancer ! |
| last | `practice_ranger_starters` | Your starters. Steady Breath works from floor 1, Hobble from floor 5, Patience from floor 10. Tap (i) to read them. | Vos départs. Souffle posé dès l’étage 1, Entrave dès l’étage 5, Patience dès l’étage 10. Touchez (i) pour les lire. |

### The close (last step, every calling)

| Key | EN | FR |
|---|---|---|
| `practice_close` | That is the fight! The rest is the climb: the Heat, the doors, the merchant by the fire (I hope for bread). Finish the dummy, or end the practice. | Voilà le combat ! Le reste, c’est l’ascension : la Chaleur, les portes, le marchand au coin du feu (j’espère du pain). Achevez le mannequin, ou finissez l’entraînement. |

### The offers (the sheet before a climb)

| Key | EN | FR |
|---|---|---|
| `practice_offer_title` | Practice with Vica first? | Un entraînement avec Vica d’abord ? |
| `practice_again_title` | Practice with Vica again? | S’entraîner encore avec Vica ? |
| `practice_again_body` | Woof! The practice fight for this calling, before you climb. Nothing in it counts. | Wouf ! Le combat d’entraînement de cette vocation, avant de grimper. Rien n’y compte. |
| `practice_offer_body_mage` | Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your ink, your Lines button and your first strokes. Nothing counts: you cannot lose. | Wouf ! Un court combat contre un mannequin, et je vous montre comment joue votre vocation : lancer, relancer, votre encre, le bouton Traits et vos premiers traits. Rien ne compte : vous ne pouvez pas perdre. |
| `practice_offer_body_warrior` | Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your Fury and your starters. Nothing counts: you cannot lose. | Wouf ! Un court combat contre un mannequin, et je vous montre comment joue votre vocation : lancer, relancer, votre Fureur et vos départs. Rien ne compte : vous ne pouvez pas perdre. |
| `practice_offer_body_rogue` | Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your Edge and your starters. Nothing counts: you cannot lose. | Wouf ! Un court combat contre un mannequin, et je vous montre comment joue votre vocation : lancer, relancer, votre Fil et vos départs. Rien ne compte : vous ne pouvez pas perdre. |
| `practice_offer_body_cleric` | Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your Watchfire and your starters. Nothing counts: you cannot lose. | Wouf ! Un court combat contre un mannequin, et je vous montre comment joue votre vocation : lancer, relancer, votre Feu de veille et vos départs. Rien ne compte : vous ne pouvez pas perdre. |
| `practice_offer_body_ranger` | Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your Aim and your starters. Nothing counts: you cannot lose. | Wouf ! Un court combat contre un mannequin, et je vous montre comment joue votre vocation : lancer, relancer, votre Visée et vos départs. Rien ne compte : vous ne pouvez pas perdre. |

The buttons stay as they are (Practice, Skip, Next, End practice, Don't ask again).

## Not changed

`practice_counter`, `practice_dummy_name`, the buttons, and `practice_offer_body` (the unused base text).
The 388 and 389 wording of the Drawer is kept: nothing here says "mana" or "spell" for the Drawer except
step 3's shared line, whose Drawer copy says ink.
