# The Tracker's sweeps (the ranger)

The numbers behind `docs/proposals/tracker-skills.md`. Every cell: QA's seeds (2001
on), the Tower with every unlock, ranger only; **careful** = greedy cards at Heat 0 /
Heat 3, 1,500 climbs; **fresh** = no unlock, 1,000 climbs. Sweep switch:
`TOWER_SWEEP_AIM` (`N` the top, `x=` the Called Shot, `nobust`, `st=breath+hobble+patience`;
`on` the built Tracker). The bot rerolls nothing while the shot is ready.

**Targets:** careful about 15 % / 5 % (±3); fresh floor 14 to 15.

| Cell | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| **Today's ranger** | 13.2 % | 3.9 % | 11.6 |
| Aim 3, ×2, scatter | 25.1 % | 8.8 % | 14.1 |
| Aim 4, ×2, scatter | 21.1 % | 8.1 % | 13.2 |
| Aim 4, ×2, a notch lost (no scatter) | 24.1 % | 9.7 % | 13.5 |
| Aim 4, ×1.5 | 16.7 % | 5.4 % | 12.4 |
| Aim 5, ×2 | 19.1 % | 6.0 % | 12.7 |
| Aim 5, ×1.5 | 15.5 % | 3.5 % | 12.3 |
| Aim 4, ×1.5, the three starters | 19.3 % | 7.3 % | 12.9 |
| **Aim 5, ×1.5, the three starters** (built) | **18.0 %** | **6.5 %** | **12.7** |

**Confirmed at 4,000 seeds** (fresh 2,500), the build (`TOWER_SWEEP_AIM=on`, the live
numbers of `tracker_core.dart`):

| | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| Today's ranger | 12.9 % | 3.6 % | 11.5 |
| **The Tracker** | **17.9 %** | **6.0 %** | **12.6** |

The careful ranger sits on the band's top; the fresh one about a floor and a half
short, the rogue's pattern: what lifts the fresh ranger (a lower top, a bigger shot)
lifts the careful one more.
