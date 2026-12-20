# Tower first-discovery tips: inventory for 405 (UX-2, 20 Dec 2026)

One mechanism carries most of the "New: ..." lines: `lib/screens/tower/tower_discovery.dart`
(`towerDiscoveryProvider`, pref `tower_discovery_v1`, `reach(id)` queues one line, `TowerRevealLine`
shows it as a gold-bordered black box, tap to close, text `discover_<id>`). Everything below is in
`lib/screens/tower/` or `lib/screens/fight/`, none in `lib/tutorial/` (Core), except the practice offer.

## Persisted "first time" moments
| # | Name | Trigger (flag) | Key = current text |
|---|---|---|---|
| 1 | New: Stats | floor 2 reached, or first non-die/gear reward (`stats`) | discover_stats = "New: Stats. Your health, armour and abilities are here." |
| 2 | New: Gear | first gear/bundle reward taken (`gear`) | discover_gear = "New: Gear. What you wear lives here." |
| 3 | New: Dice (+ Spells tab) | first die/skill/fuse reward (`dice`) | discover_dice = "New: Dice. The dice you roll live here." |
| 4 | New: coins | first floor with coins > 0 (`gold`) | discover_gold = "New: coins. Spend them at stalls and with merchants." |
| 5 | New: the weather | floor 2 reached (`weather`); the tag then says its effect, tap to read | discover_weather = "New: the weather. Its tag now says what it does; tap it to read." |
| 6 | New: the Marks shop | Tower start page once a climb has ended (`marks`), tower_start_screen.dart:218 | discover_marks = "New: the Marks shop. The Ash Marks you earn buy perks, looks and clans." |
| 7 | Double-tap your hero | first bonfire, pref `tower_inventory_hint_seen`, spent by the double-tap (tower_inventory.dart:316/354) | tower_inv_hint = "Double-tap your hero" |
| 8 | Face tip (one line about a die's face) | first die picked in any fight, pref `fight_face_tip_seen` (shared with the story) | face_tip_deals "Deals {n} damage", face_tip_heals, face_tip_blocks, face_tip_mana(_mage), face_tip_status |

## Silent unlocks (no line today): good candidates for a Vica moment
- `fast` (floor 3): the FAST pill. `odds` (floor 3): dodge/crit/block pips. `kept` (first die kept): the Kept strip.
- Clan oaths (after the first floor-10 boss), the Green Descent card (after the first win): Core's `lib/data/tower/tower_discovery.dart`. Heat has an enum entry but no screen gates on it.

## Shown every time (not one-time) but explain something new
- Floor arrival pop-in (once per landing, pref `tower_arrival_seen`): the weather card with its art ("Rain ... Tap to close") on every weather floor; elite/warden/hex/ambush rows; perception line `tower_perception_dice_hint_long` ("Not yet legible. Enough Perception, and their dice show.").
- Ambush banner (tower_popins.dart): "Ambush!" / "The foes strike first."
- Sudden-event intro card (once per floor+kind, memory only): "Sudden event" + a tease line per kind (test, rival, shortcut, parley, merchant, bargain).
- Event modal notes: tower_event_modal_choose / _forced.
- Fight lines: roll_hint, dice_pick_hint, dice_picked_hint, dice_weak_hint, confirm_hint, fight_fast_hint, fight_auto_roll_hint; weak/resist badge tip; odds pip tips; kept-strip text; foe banner "Tap again to fight" / "Your Perception cannot read it."; "Perception shows their dice."
- Offer/pouch/clan/market/hero screens: tower_swipe_hint, tower_levelup_hint, tower_place_hint, tower_carte_hint (Heat rules), tower_clans_intro, tower_clan_sworn_hint, tower_market_hint, tower_pouch_*_hint, tower_hint_people, tower_doll_*_hint, tower_perks_hint.

## Defects spotted on the way (not mine to fix)
1. `discover_spells` has no string: the first spell reward calls `reach('spells')` (tower_bookmarks.dart:95), whose line would show the raw key. Only six `discover_*` strings exist (stats, gear, dice, gold, weather, marks).
2. tower_bookmarks.dart:92 returns before `reach()` when Tower motion is Off, so gear/dice are never discovered by rewards in that setting.
3. "Double-tap your hero" shows from the first bonfire, before the Gear tab is discovered.
