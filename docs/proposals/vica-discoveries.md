# Vica introduces the Tower's firsts (EN + FR, a draft for the user)

For UX-2's 2.10.405: Vica says each "New: …" line and the silent unlocks, in her voice from the practice lines
(`vica-tutorial.md`): first person, warm, short, a "Woof!" only on the first. Two short sentences at most, a small bubble on a phone:
**what it is, then what to do with it.** Text only; the keys and triggers are UX-2's inventory
(`docs/ux-shots/vica-walk/tower-first-discovery-inventory.md` on `claude/ux-2-shots`). The keys below are the
inventory's, except the silent unlocks, which have no key today: UX-2 and Core name them.

Rules kept: no tunable figure in the text (the floors in the trigger column are triggers, not text); the Drawer's wording
follows the `_mage` copies (Ink, Lines); French « vous », narrow no-break space before `: ; ! ?`.

## (a) The persisted "first time" lines (one per discovery id)

| Id / key | Trigger | EN | FR |
|---|---|---|---|
| `discover_stats` | Floor 2, or the first reward that is not a die or gear | Woof! These are your Stats: health, armour and abilities. Peek in whenever you wonder how you are doing. | Wouf ! Voici vos Stats : santé, armure et aptitudes. Jetez-y un œil quand vous vous demandez où vous en êtes. |
| `discover_gear` | The first piece of gear taken | That is your Gear: what you wear. Look here when you find a better piece. | Voilà votre Équipement : ce que vous portez. Regardez ici quand vous trouvez mieux. |
| `discover_dice` | The first die, skill or fusion reward | Those are your Dice, the ones you roll. Come here to see their faces and to set a skill on one. | Voilà vos Dés, ceux que vous lancez. Venez ici voir leurs faces et poser une compétence sur l’un d’eux. |
| `discover_spells (new)` | The first spell reward (the Drawer reads Lines) | You know a spell now! Find it under Spells and cast it during a round, before you confirm. | Vous connaissez un sort ! Il est dans Sorts : lancez-le pendant un tour, avant de confirmer. |
| `discover_spells_mage (new, Core hook)` | The same, for the Drawer | You know a line now! Find it under Lines and draw it during a round, before you confirm. | Vous connaissez un trait ! Il est dans Traits : tirez-le pendant un tour, avant de confirmer. |
| `discover_gold` | The first floor with coins | Coins! Spend them at the stalls and with the merchants. I hope someone sells bread. | Des pièces ! Dépensez-les aux étals et chez les marchands. J’espère qu’on y vend du pain. |
| `discover_weather` | Floor 2 | There is weather now. Tap its tag and I will tell you what it does to the fight. | Il y a de la météo, maintenant. Touchez son étiquette et je vous dis ce qu’elle change au combat. |
| `discover_marks` | The start page, once a climb has ended | These are the Marks, the Ash Marks you earn. Spend them on perks, looks and clans. | Voici les Marques, les Marques de cendre que vous gagnez. Dépensez-les en avantages, en looks et en clans. |

`discover_spells` has no string today (UX-2's defect 1): this is its first. A Drawer says "Lines" and "line" there: the
manager's choice is a `discover_spells_mage` copy through Core's calling-label hook (or UX-2 passes the hero's calling
to the key); until then the Drawer would read "Spells".

## (b) The double-tap hint

| Key | Trigger | EN | FR |
|---|---|---|---|
| `tower_inv_hint` | The first bonfire | Double-tap your hero: I will show you what you carry. | Touchez deux fois votre héros : je vous montre ce que vous portez. |

## (c) The silent unlocks (no line today; names for UX-2 and Core to wire)

| Proposed key | Trigger | EN | FR |
|---|---|---|---|
| `discover_fast` | Floor 3: the FAST pill | Floor 3! FAST lets the rounds play themselves. Tap it to take over again. | Étage 3 ! RAPIDE laisse les manches se jouer seules. Touchez-le pour reprendre la main. |
| `discover_odds` | Floor 3: dodge, crit and block pips | See the little pips? They are your odds to dodge, to crit, to block. Tap one to read it. | Vous voyez les petits points ? Ce sont vos chances d’esquiver, de frapper fort et de parer. Touchez-en un pour le lire. |
| `discover_kept` | The first die kept | A die you keep waits in the Kept strip while the others roll again. Tap a die to keep it. | Un dé gardé attend dans la rangée des Gardés pendant que les autres sont relancés. Touchez un dé pour le garder. |
| `discover_oaths` | After the first floor-10 boss | A clan that counts you as its own may take your oath before a climb. Its die is in your bag from the first floor. | Un clan qui vous compte parmi les siens peut recevoir votre serment avant l’ascension. Son dé est dans votre sac dès le premier étage. |
| `discover_descent` | After the first win | You won! A second way down opens: the Green Descent. Look for it on the start page. | Gagné ! Une seconde voie s’ouvre : la Descente verte. Cherchez-la sur la page de départ. |
| `discover_heat` | After the first win | The Heat: the hotter the climb, the more Marks it pays. Pick a level before you start. | La Chaleur : plus l’ascension est chaude, plus elle rapporte de Marques. Choisissez un niveau avant de partir. |

## (d) The face tip

| Key | Trigger | EN | FR |
|---|---|---|---|
| `discover_facetip` (proposed) | The first die picked in any fight (`fight_face_tip_seen`, shared with the story) | That little tip says what the face does: a blow, a guard, a heal. Tap a die any time to read it again. | Cette petite bulle dit ce que fait la face : un coup, une garde, un soin. Touchez un dé quand vous voulez la relire. |

The one-line tips themselves (`face_tip_deals`, `face_tip_heals`, `face_tip_blocks`, `face_tip_mana`, `face_tip_status`) are unchanged:
Vica says the first one, the rest are the game's own words, as the numbers change.

## Notes

- The trigger of the Heat line is UX-2's call: Heat has an enum entry but no screen gates on it today, and the Green
  Descent line should come at the first win too. One bubble per moment.
- All lines are the tutorial's Vica: where a line says "I", it is her; nothing says what she cannot know.
- The "bread" in the coins line is the one joke, from her story-mode remarks (`vica_profitApproved`); no other line has one.
- The old "New: …" boxes are dropped when Vica's bubbles take over; the same keys carry the new text (UX-2 decides whether the
  keys are kept).
