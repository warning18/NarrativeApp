# Tower round: Narrative's test and proposals (text, EN and FR)

Docs only, no code. I read every Tower string on `main` after v2.10.32 and the rules-4 / coins / heat keys that are in it (439 keys: `tower_*`, `chapter_goal_*`, `chapter_chest_*`), ran the typography checks (no-break spaces, curly apostrophes, `(s)`, length), and read the oath, offer, heat, perk, gamble and stall text against the clans' lore. I did not play the Tower on a device; the findings are from the text and from how the code fills it (`tower_offer_view.dart`, `tower_oath_moment.dart`, `tower_peaceful_cards.dart`).

**Result in one line:** typography is clean (no straight apostrophes, every `: ; ! ? %` has its no-break space); the real problems are grammar when a clan's one-word name is dropped into a sentence, three stale words after the coins change, figures written into text that Core can tune, and a handful of long or doubled lines.

Order: bugs first (S, quick wins), then simplify/shorten, then removals, then the few additions. Every item: what, why, size (S/M/L), risk, what the player notices. Strings are EN / FR; FR follows the lint rules.

## A. Bugs (quick wins, all S)

### A1. Oath cards put a bare clan word into a sentence (FR is broken, EN half)
`towerClanName` returns the one-word short name (`Veille`, `Pacte`, `Marais`, `Corneilles`, `Dominion`, `Pénitents`, no article), and three strings build sentences around it.
- `tower_oath_title`: « Veille vous offrent leur serment » (wrong number and no article), EN “Dominion offer you their oath” (no “The”).
- `tower_oath_ask`: « Jurer à Marais ? », « Jurer à Pacte ? » (should be “au Pacte”, “aux Corneilles”).
- `tower_merchant_half_price`: « …prêté serment à Veille ».
Why it matters: every oath offer shows one of these, in FR for all six clans. Size S (3 strings, plus 3 one-line calls of `nameFor` instead of `shortFor` in `tower_offer_view.dart` / `tower_oath_moment.dart` / `tower_peaceful_cards.dart`). Risk: low; the full name is longer (“Le Pacte des Cendres”), the title wraps on 320 px. Player notices: the oath card reads like French.

| key | EN | FR |
|---|---|---|
| `tower_oath_title` | {clan}: an oath offered | {clan} : un serment offert |
| `tower_oath_ask` | Swear to {clan}? | Prêter serment : {clan} ? |
| `tower_merchant_half_price` | Half price for those sworn to {clan} | Moitié prix pour qui a prêté serment : {clan} |

Without the code change (strings only, bare names): `tower_oath_title` “Oath · {clan}” / « Serment · {clan} », `tower_oath_ask` “Swear? {clan}” / « Prêter serment ? {clan} ». It works, but reads like a label, not a sentence; I recommend the code change.

### A2. Unlock banners: number and agreement
`tower_unlock_banner_vigil` (EN) says “the Vigil think you worthy of **their**” while the same clan elsewhere is “thinks”; FR `…_mire`, `…_penitents` say “vous jugent **dignes**” while the other four say “digne” (the player is one person). Make all six singular-collective in EN (“thinks … its”) and « digne » in FR. Size S, risk none, notice: none consciously.

### A3. The merchant's receipt still says marks
`tower_event_merchant_paid`: “Bought from the merchant: {paid} marks.” The stall takes coins since v2.10.x. Replace and drop the figure (the stall already showed it): EN “Bought from the merchant.” / FR « Acheté au marchand. » Size S, risk none.

### A4. “Un Élite” (gender)
`tower_event_shortcut_elite` “An Elite stands in the fight's place” / « Un Élite prend la place du combat » and `…_pack` « combat en Élites »: *élite* is feminine in French. Keep the tag word `tower_floor_elite` « Élite » (a label), but write the sentences with an adjective:

| key | EN | FR |
|---|---|---|
| `tower_event_shortcut_elite` | An Elite stands in the fight's place. | Un adversaire d’élite prend la place du combat. |
| `tower_event_shortcut_pack` | The whole pack fights as Elites. | Toute la meute combat en élite. |

Size S, risk none.

### A5. A figure written into the text
Four strings carry a number Core may tune, which would then lie:
- `tower_rank_up_text` “(+25% to its numbers)”.
- `tower_hex_tag` “Hex: foes x1.15” (also an ASCII x; FR « ×1,15 »).
- `tower_bargain_body` “a tenth of your health”.
- `chapter_chest_met`'s `(s)` (not Tower, but in the same block).

| key | EN | FR |
|---|---|---|
| `tower_rank_up_text` | No free face left on your die: this skill grows a rank stronger. | Plus de face libre sur votre dé : cette compétence gagne un rang. |
| `tower_hex_tag` | Hex: foes stronger | Mauvais sort : adversaires plus forts |
| `tower_bargain_body` | He enters some of your health in his ledger, and a point where you strike, until the climb ends. | Il inscrit dans son registre un peu de votre santé, et un point là où vous frappez, jusqu’à la fin. |
| `chapter_chest_met` | {m} of 3 goals met | {m} sur 3 objectifs atteints |

If the real figure is wanted on the tag, give it an `{n}` slot filled by the code (Core's number, in the code's format) instead of writing it. Size S, risk: the hex tag loses its figure (it is on the gamble card's line already in words).

### A6. Two French names for the same thing
The hex is « Mauvais sort » (gamble outcome) and « Maléfice » (the tag). A5 settles it on “Mauvais sort”. Size S.

### A7. FR vocabulary drift
| drift | where | proposal |
|---|---|---|
| ennemis / adversaires | `tower_ambush_tag` “les ennemis frappent d’abord” vs « adversaires » everywhere else | « les adversaires frappent d’abord » |
| montée / ascension | `tower_leave_confirm`, `tower_victory` “la montée” vs « ascension » in 20+ strings | `tower_leave_confirm`: « L’ascension s’arrête et rapporte ses marques » (keep « montée » in the victory line, it is poetry) |
| chef / boss | chapter goals “Vaincre le chef” vs Tower “boss” | keep « chef » in the chapter goals (the story's word) and « boss » in the Tower; note it, do not change |
| Réussite/Échec vs Réussi/Raté | `tower_event_pass/fail` vs `tower_event_passed/failed` | `…_failed` « Échoué » (so labels and results use one pair) |
Size S, risk none.

## B. Shorten (small screens, fewer words)

The 8 longest FR lines (over 110 characters) wrap to four lines at 320 px. Shorter versions, same meaning, no figure:

| key | now (FR chars) | EN | FR |
|---|---|---|---|
| `tower_merchant_body` | 147 | Salves, potions, the odd boon: by candlelight, for coins. Nothing here leaves the Tower. | Onguents, potions, parfois une faveur : à la chandelle, contre des pièces. Rien ne quitte la Tour. |
| `tower_oath_late_penitents` | 125 | You climb as if you owed someone. The Penitents know that, and have room to kneel. | Vous montez comme si vous deviez quelque chose. Les Pénitents connaissent cela : ils ont de quoi s’agenouiller. |
| `tower_oath_line_mire` | 119 | The Mire Courts forget nothing. Swear, and they will remember you kindly. | Les Cours du Marais n’oublient rien. Prêtez serment, et elles se souviendront de vous avec bonté. |
| `tower_offer_frame_body` | 117 | News climbs a stair faster than a climber. Those who watched you pass have sent someone to the landing. | La rumeur monte un escalier plus vite qu’un grimpeur. On vous a vu passer : quelqu’un attend sur le palier. |
| `tower_perk_early_word_line_r4` | 116 | Wardens and bosses give extra flask potions; the late oath comes sooner. | Gardiens et boss donnent des potions en plus ; le serment tardif vient plus tôt. |
| `tower_heat_pyre_line` | 114 | Some floors give nothing now, and foes are tougher above. | Certains étages ne donnent plus rien, et les adversaires sont plus coriaces plus haut. |
| `tower_rank_up_text` | 110 | (A5) | (A5) |
| `tower_bargain_body` | 118 | (A5) | (A5) |

Size S, risk none (keys unchanged). The player notices: fewer lines to read on the cards that matter.

## C. Remove or merge (counts most)

### C1. Doubled strings
- `tower_event_pass` / `tower_parley_pass` and `…_fail` are identical (Pass / Fail, Réussite / Échec): one pair serves both. 4 keys to 2.
- `tower_event_picks_note_one` has the same FR as `tower_event_picks_note` (« choix » does not change): fine, but the EN pair could be one line without a number: “May change with your Level Up: picks still to take before this check.” (and FR already has no gender/number issue). 2 keys to 1.
- Probable duplicates from the drafts: `tower_merchant_salve/potions` and `tower_stall_salve/potions` (same text), `tower_merchant_boon(_text)` and `tower_stall_boon(_line)`. Cleanup to confirm which side the code reads, then delete the other: up to 7 keys.
Size S (Cleanup), risk: low if the grep is done first.

### C2. Four “is on the card” lines that repeat what the card already shows
`tower_spoils_worn` (“Worn at once if it beats what you wear.”) and `tower_spoils_bag` (“Into the bag, for the next fights.”) restate the card's own icon; `tower_gear_lost_line` (“The piece you wear is lost: the Tower has no inventory.”) is said again by `tower_gear_replace_title`. Propose to keep the two that carry a rule (`tower_gear_lost_line`, `tower_spoils_worn`) and drop `tower_spoils_bag` and `tower_gear_empty_line`. Size S, risk low (a first-time player loses one hint; the bag icon is on the card).

### C3. The menu line
`tower_menu_sub` “Thirty floors, no story.” and `tower_tagline` “Thirty floors. One way up.” both say thirty; the Tower now has a clerk, a stair-chandler, clans and boss lines, so “no story” is no longer true. Proposal: `tower_menu_sub` “One way up.” / « Un seul chemin. » and let `tower_tagline` carry the thirty. Size S, risk none. (Also: `tower_floor_of` writes “of 30” into the string; if the floor count ever moves it must move with it.)

## D. New (a few; D1 is superseded by F1)

### D1. A line per band for the death screen
`tower_death` is one line for 29 floors. Three variants by band (the bands exist: `tower_band_1..3`), no figure, replacing the single line:

| band | EN | FR |
|---|---|---|
| Lower Stairs | The stair keeps what you could not carry. You reached floor {n}. | (unchanged) |
| Middle Halls | The Halls close behind you. You reached floor {n}. | Les Salles se referment derrière vous. Vous avez atteint l’étage {n}. |
| The Crown | The air was thin, and the top was near. You reached floor {n}. | L’air était mince, et le sommet était proche. Vous avez atteint l’étage {n}. |

No gendered participle with *vous*. Size S (3 keys, one branch in the end screen), risk: needs UX to pick by band; noticeable only to players who die more than once. Optional.

### D2. Clan specialty lines for the pouches
In flight (Core's request); nothing to add here.

## E. What I could not test, and the open point
- The banner and the late-oath lines are only as good as the card they sit on: pictures from UX are the real test of length at 320 px.
- Clan lore: I found no clash. The Vigil's “keeps the count of the dead” matches the Wall of Names; the Compact's “trades in what burns down” its Cinder name; the Mire's “forgets nothing” the Courts; the Crows' salt and tide the ports. The one weak spot is the Dominion, whose line (“lamps lit, books closed”) fits the Lantern but does not yet say what the Tower asks of it.
- Where the Tower stands in the world is “later” (the user's decision); nothing here depends on it.

## F. The user's roguelike checklist: the words (added)

Core leads the rules, UX the screens, Maps the rail; these are only the words, no figure in any line. Excludes the daily climb, as asked.

### F1. Death recap (gap 3): the words of the end screen, S, new keys
The recap needs three kinds of text: a heading, labels for the build, and one hint line chosen by what ended the climb. D1 above (a line per band) is superseded by this: if the recap is built, the band line is its first sentence.

| key | EN | FR |
|---|---|---|
| `tower_recap_title` | How the climb ended | Comment l’ascension s’est achevée |
| `tower_recap_killed_by` | Floor {n}: {foe} had the last word | Étage {n} : {foe} a eu le dernier mot |
| `tower_recap_build` | Your build | Votre équipée |
| `tower_recap_clan` | Sworn to {clan} | Serment prêté : {clan} |
| `tower_recap_no_clan` | Sworn to no one | Aucun serment prêté |
| `tower_recap_gifts` | Gifts taken | Dons reçus |
| `tower_recap_dice` | Dice in play | Dés en jeu |
| `tower_recap_gear` | Gear worn | Équipement porté |
| `tower_recap_coins_left` | Coins unspent: {n} | Pièces non dépensées : {n} |

`tower_recap_killed_by` must not use « Terrassé » (it agrees with the player): use « Étage {n} : {foe} a eu le dernier mot » / EN “Floor {n}: {foe} had the last word”.

One hint by cause (picked by Core from what the run shows; each says what to try, not what to feel):

| cause | EN | FR |
|---|---|---|
| fell on a warden or boss | Wardens and bosses hit hard: take the heal before the fight, not after. | Gardiens et boss frappent fort : prenez le soin avant le combat, pas après. |
| coins left unspent | Coins are lost at the end of a climb: spend them at the stall. | Les pièces se perdent à la fin de l’ascension : dépensez-les à l’étal. |
| no oath sworn | A clan's oath changes how the stair plays: try one next climb. | Le serment d’un clan change la façon de monter : essayez-en un à la prochaine ascension. |
| low health on arrival | You reached the floor already worn down: rest at the next landing. | Vous arriviez à l’étage déjà à bout : reposez-vous au prochain palier. |
| default | The stair is the same every climb; you are not. | L’escalier est le même à chaque ascension ; pas vous. |

Size S for the text (9 keys + 5 hints); the cause detection is Core's. Risk: the hint must be true, so every hint needs a rule Core can test. Player notices: a reason and one thing to try.

### F2. Doors every few floors (gap 2): names and one line each, S
The door row needs a name, a one-line promise and, on the rail, a short tag. No figures; the better loot of an Elite door is said as “a finer chest”.

| door | tag EN / FR | line EN | line FR |
|---|---|---|---|
| Rest | Rest / Repos | A quiet landing. You get your breath back and nothing more. | Un palier calme. Vous reprenez votre souffle, rien de plus. |
| Hard way | Elite / Élite | A tougher guard, and a finer chest behind him. | Un garde plus coriace, et un coffre plus beau derrière lui. |
| Stall | Stall / Étal | The Stair-Chandler is lit tonight. | Le Marchand de lumière a allumé sa chandelle. |
| Event | Chance / Hasard | A door that was not on the stair yesterday. | Une porte qui n’était pas sur l’escalier hier. |
| Quiet (when nothing else) | Stair / Escalier | Just the stair. | Seulement l’escalier. |

Header: `tower_doors_title` EN “Choose a door” / FR « Choisissez une porte ». A door is a choice, so each line says what you gain and what you risk in a half-sentence (the Elite door says “tougher”). Size S, risk: the Rest line must stay true to Core's rule; the Event door must not hide a loss. Player notices: a real choice with the price on the face.

### F3. Names for the rare rule-changing cards (gap 1): a pattern, S per card
Core designs the cards; the wording rule so they read as different from a stat boost: the name is a noun phrase (what the card *is*), the line one verb in the present (what it *does to a rule*), no number if a tuning value, never “+”. Pattern and examples:

| name EN / FR | line EN / FR |
|---|---|
| Borrowed Hour / L’Heure empruntée | Once a climb, a lost fight is fought again. / Une fois par ascension, un combat perdu se rejoue. |
| The Open Door / La Porte ouverte | Every door row shows one door more. / Chaque rangée de portes en montre une de plus. |
| Salt in the Ledger / Du sel dans le registre | Coins you hold when you leave are kept, in part, as marks. / Les pièces qui vous restent en partant se gardent en partie sous forme de marques. |
| Last Lamp / La Dernière Lampe | At your lowest, a potion drinks itself. / Au plus bas, une potion se boit d’elle-même. |
| Two-Faced Die / Le Dé à deux faces | A die with a skill on every face rolls twice. / Un dé dont chaque face porte une compétence se lance deux fois. |

Illustrations of the wording, not a design; Core decides the rules. Size S per card, risk: wording written before the rule can promise too much. Player notices: a card that reads like a rule, easy to tell from a +damage.

### F4. Pacing words (gap 4): only if the climb is trimmed
If QA's measure finds a climb past about 30 minutes and Core trims text-heavy cards: the shortest wording is already in section B; for the parley and bargain cards the body line (“It wants a word, not a blow…”, the Tally-Clerk's offer) can drop to the title and the two buttons. Size S, risk: loses the Tower's small voice. Not recommended unless the measure forces it.
