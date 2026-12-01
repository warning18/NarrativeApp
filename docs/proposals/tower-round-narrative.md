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

## D. New (a few)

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
