# 2.10.540: the first Descent a player begins with its own rules

28 December 2026. Until 2.10.539 the app began a Green Descent without
`descentStart`: none of its rules since 2.10.470 reached a player (see
`test/qa_app_start_is_sim_start_test.dart`). Played by hand through the real
screens, begun from the menu, FR 384x832 and EN 360x640; the stores and depth
24 opened from real descents kept at that moment. Heads: 66d5af93c, then
f06f6cb24 and ca4c0d1fc for the stores.

## Seen working

Start, map, events, trader, three rare merchants, deep Treasure, weather and
storm told, Fury and the arts, "Votre Visée ne sert à rien dans la Descente",
« Sans effet ! » (never two rounds lost in a row), guardians, death, both ends,
"Redescendre, même héros" (its rules on), an app closed in mid-fight, a descent
begun on the old start and finished on the new version (its old rules kept).
On 300 maps: no forced ambush, no storm untold, the map and the fight agree on
every Elite (6,322 fights).

## Found and fixed in this version

- The boon ("pick of three") took 15 coins and showed no card: in the released
  game since 2.10.470. The rare merchants' choices too.
- A rare merchant's wares read as raw keys, with the flask's icon.
- The wrong merchant in the picture, on the stall and by the fire.

## Left, not blocking

1. An ambush, a dark floor, high ground or a shrine is told before the fight in
   the Tower, never in the Descent (possible from depth 5).
2. The calling's page of a descent still promises the Tracker's "next face",
   which sleeps there (the Inker's too, by the same rule).
3. On 360x640 the arrival notice hides its third line (the storm's) with no sign
   that it scrolls.
4. The end page says "Boss" for a guardian the fight calls "Gardien".
5. The Heat page of a descent speaks of "the plain climb".

## Series of 20 games, the memory carried over (f06f6cb24)

| Player | Games | Wins | Cap or before |
|---|---|---|---|
| New, Tower | 16,000 | 3.86 % | 4 % |
| Every unlock, Tower | 8,000 | 24.85 % | 24.73 % without memory (Core) |
| Careful mage, greedy / spell | 2,400 | 23.33 / 18.96 % | 25 % |
| Careful cleric, greedy / spell | 2,400 | 23.04 / 22.96 % | 27 % |
| Descent, every unlock | 20,000 | 31.27 % | 31.74 % without memory |
| Descent, no unlock | 10,000 | 4.43 % | 4.33 % without memory |

Paired with no memory on the same seeds, the careful players move by -0.08,
+0.00 (cleric), +0.29 and +1.25 points (mage), each within ±1.4.

## Live only in one place

- Tower: a climb begun by the app equals the simulator's in every saved field
  (five callings, new, veteran, Heat 2). Heat à la carte was not compared.
- In the app only: the December fixes inside a fight (`towerDecFixes`), and
  three rare effects the simulator says it does not play (a shield's reflect, a
  free reroll next round, a charged momentum).
- Off in the tests unless a file turns them on (test files that do):
  the fight waiting for its effects (5), the Tower's entry (3), the pouch's
  tear (4), the hero's idle (4), the Market's room (7), the weather notice
  staying (8), the pouch's Take (9), the discovery (11), the ambush without the
  fire (11), the Descent on the first page (11), the bonfire (32).
- The story's fights were not compared with the simulator's.
