# Tower: the missing art (inventory, Art, 4 Dec 2026)

No generation yet. Checked on `origin/main` (UX's code is read from `lib/screens/tower/`; I also asked UX to confirm what is drawn in code). Rule from the user: icons and creative work come from PixelLab, small icons at the smallest canvas (16x16), not drawn in code. Costs are first tries + retries (about +40%), in gens; the balance is about 735.

## A. Missing or broken today

| # | Element | Where it shows | Size | What there is today | Gens (first + retries) |
|---|---|---|---|---|---|
| 1 | **Shrine and Cache door signs** | the door step cards and the rail's fork marks (`TowerDoorKind.shrine`, `.cache`) | 16x16 (1x rail, 2x card) | none: `assets/visuals/tower_doors/` holds only event, market, rest, elite, so these two kinds point at a file that does not exist (a broken image) | 2 + 2 = **4** |
| 2 | **Bargain characters, 5 new** (Cup-Factor / broker, Ember Sister, Croupier, Smith, Courtier) | the Bargain store card beside the deal (`TowerNpcFigure`) | 64x64, one view | none: the Tally-Clerk's `clerk.png` is the only Bargain figure (`towerNpcNames` = chandler, clerk, guardian) | 5 + 5 = **10** |
| 3 | **Tally-Clerk in the new style** (to match the five) | same | 64x64 | `tower/npc/clerk.png`, old colour recolour | 1 + 1 = **2** |
| 4 | **Floor-arrival pop-in icons** (boss, warden, ambush, elite, hex, affix, weather, storm, heat) | the arrival pop-in (`tower_arrival.dart`, Material icons star, shield, warning_amber, military_tech, auto_awesome, bolt, cloud, thunderstorm, local_fire_department) | 16x16 | stock Material icons. Elite can reuse the door skull, so 8 new | 8 + 3 = **11** |
| 5 | **Event and tag glyphs not yet wired** (timer, history, leave, warning, dice fallback) | the event card tags (`tower_event_card.dart`: timer_outlined, stairs, local_drink_outlined, healing, casino_outlined, auto_awesome_outlined) | 16x16 | my 5 are drawn in code at 24 px (not PixelLab); the 8 PixelLab 24 px glyphs (setback, shortcut, rival, merchant, bargain, parley, boon, heat) are handed to UX but the card still shows Material icons (UX to confirm) | redo the 5 in PixelLab: 5 + 2 = **7** (the 8 PixelLab glyphs: wiring only) |
| 6 | **Offer and reward icons** (gold, gear/shield, skill, fuse, stat point) | `tower_offer_view.dart`: monetization_on, shield, auto_awesome, merge_type, add | 16x16 | stock Material icons. Gold can reuse the door coin, so 4 new | 4 + 2 = **6** |

## B. Optional or consistency items

| # | Element | Size | Today | Gens |
|---|---|---|---|---|
| 7 | Stats radar bookmark glyph | 24 px | drawn in code (PixelLab gave a star and a spider web) | 1 + 2 = **3** |
| 8 | NPCs `chandler`, `guardian` in the new dark style (to match the Bargain five) | 64x64 | old colour recolours | 2 + 2 = **4** |
| 9 | Peaceful plates `tower_parley`, `tower_shop`, `tower_bargain` | 180x320 (x2) | the old ink-grey recolours, lighter than the stairs and the ward and boss B plates | 0 (the same darker recolour) or a repaint 3 + 3 = **6** |
| 10 | End-screen art: `tower_win` and `tower_lose` plates | 180x320 | old recolours; the recap vignette ("the fall") is new | 0 (darker recolour) or 2 + 1 = **3** |
| 11 | Door cards' own vignettes for Shrine, Cache (and Rest, Elite), if the door step shows a picture beside the sign | 96x64 | none (signs only) | 4 + 2 = **6**, only if UX wants them |

## C. Already done or decided (not in the total)
Foe icons for the six Tower foes (wired); the 47 recropped heads (the 33 old hat-blob heads wait for the user's decision, 0 gens where a character exists); the stairs plates and dice floors; the ward and boss B recolour; the 20 hero doll figures; the six clan pouches; the rule card pictures; the weather accents; the event vignettes and the fall. The remaining `EnemyIcons._borrowed` entries are chapter foes, not Tower.

## Totals and order
- **Section A, 1 to 6: 40 gens** with retries (25 first tries).
- Section B: 7 to 10: about 16 with the repaint options (about 3 with the 0 gens recolours); 11 adds 6 if wanted.
- **Whole inventory: about 56 gens** (46 without the door vignettes).

Proposed order (cap to be set by the user):
1. **Shrine and Cache door signs (4 gens)**: a missing file today; the doors need them to be switched on.
2. **Floor-arrival pop-in icons (11)**: the pop-in is new and shows on every special floor.
3. **Bargain characters and the Tally-Clerk in the new style (12)**: one coherent set of six.
4. **Offer and reward icons (6)**, then **the five event glyphs redone in PixelLab (7)**.
5. Optional: 7 to 11 by value (the darker recolour of 9 and 10 first, at no cost).
Each item ends with a board before anything goes to UX; each icon batch is asked at 16x16 (the smallest canvas), the characters at 64 px from the existing figure.

## Group 1 done: Shrine and Cache door signs (4 Dec 2026)
`art/pixellab-doors/handoff16/door_shrine_16.png` and `door_cache_16.png` (16x16, Apollo snap). `create_image_pixen` 16x16, "a simple icon, few colours, low detail, bold silhouette ..." + a stone shrine altar with a candle / a small closed wooden treasure chest with gold bands; seeds 141 and 142. The shrine took a retry (the first drew a grey cup with a blue drop); the kept shrine is a pillared stone altar, grey (low contrast on the dark rail). 3 gens. Board `docs/art/boards/tower-doors-6.png`. Running total 3 of 40.

## Group 2 done: floor-arrival pop-in icons (4 Dec 2026)
`art/pixellab-doors/handoff_popin/arrival_<boss|warden|ambush|elite|hex|affix|weather|storm|heat>_16.png` (16x16, Apollo snap; `elite` is the door skull). `create_image_pixen` 16x16, the same style prompt as the doors, seed 151 (and 152 for the ambush retry): crown (boss), round iron shield (warden), red-edged sword slash (ambush), pink hexagram (hex), orange rune stone with a spark (affix), cloud with raindrops (weather), storm cloud with a lightning bolt (storm), big red flame (heat). 9 gens (8 + 1 retry: the first ambush was a thin dagger). Board `docs/art/boards/tower-popin-icons.png`. Running total 12 of 40.

## Group 3 (in progress): the Bargain characters (4 Dec 2026)
Five new figures, 64x64, the Tower NPC style: `art/pixellab-bargain/final/<broker|ember|croupier|smith|courtier>.png` (hard alpha). `create_image_pixflux` 64x64 img2img from the Tally-Clerk figure (strength 80), hero palette forced, seed 231, 5 first tries kept: the Cup-Factor (hooded Crow factor with a ladle and a ledger, red scarf), the Ember Sister (hooded penitent with a brazier of embers), the Last Croupier (a skull-faced dealer in a green coat and top hat with a card), the Deaf Smith (a smith with an apron, a hammer and a blue cap), the Courtier of the Reeds (a slender courtier in a teal coat with a quill). The Tally-Clerk is not redone: the five match its style as it is (saves 2 gens). Board `docs/art/boards/tower-bargain-characters.png`. Running total 17 of 40. For UX: add the five names to `towerNpcNames` and the files to `assets/visuals/tower/npc/`.

## Group 4 done: offer, reward and event icons (4 Dec 2026)
`art/pixellab-doors/handoff_icons/` (16x16, Apollo snap): offer and reward `offer_gold` (the door coin), `offer_gear` (a steel helmet), `offer_skill` (a blue-white spark star), `offer_fuse` (two linked gold rings), `offer_stat` (a red star in a dark circle); event and UI tags `tag_timer` (hourglass), `tag_history` (a clock with a back arrow), `tag_leave` (a white arrow out), `tag_warning` (a yellow triangle with a bar), `tag_dice` (a white die). `create_image_pixen` 16x16, same style prompt as the doors, seed 161, retries seed 162 (gear, leave, warning, fuse). 13 gens (9 + 4 retries). These replace the five code-drawn glyphs of the event card (timer, history, leave, warning, dice). The 8 PixelLab 24 px glyphs (setback, shortcut, rival, merchant, bargain, parley, boon, heat) are still wiring only. Board `docs/art/boards/tower-offer-event-icons.png`. **Total spent: 30 of 40** (group 1: 3, group 2: 9, group 3: 5, group 4: 13).

## Updates after acceptance (4 Dec 2026)
Group 1 accepted: the shrine's stones moved one Apollo step lighter by palette (0 gens; the dark version is `raw/door_shrine_16_dark.png`). Group 2 accepted with two retries (2 gens, seed 171): storm is now a dark cloud with a yellow zigzag bolt (no umbrella handle), affix a flat square rune tablet with an orange rune mark. Group 3 accepted as drawn. **Total spent: 32 of 40.** Handed to UX: groups 1, 2 and 3. Group 4 is made and waits for acceptance.

## Closing (4 Dec 2026)
Group 4 accepted with `offer_stat` lightened (its dark ring moved to a mid Apollo grey, 0 gens; the dark version is `raw/offer_stat_16_dark.png`). Handed to UX for v2.10.156 with the eight 24 px glyphs (`art/pixellab-tower-set/handoff/glyphs/<setback|shortcut|rival|merchant|bargain|parley|boon|heat>_24.png`; they replace: setback = trending_down, shortcut = stairs, rival = bolt, merchant = storefront_outlined, bargain = balance, parley = verified_outlined, boon = auto_awesome, heat = local_fire_department). **Final count: 32 of 40 gens** (group 1: 3, group 2: 11, group 3: 5, group 4: 13); the 8 left stay unspent, the optional items are not approved.
