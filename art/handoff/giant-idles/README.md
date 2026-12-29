# Blank Judge: body-only idles (0 generations, by hand)

The plate (arch, window, wall, side chains, ledge) is perfectly still: checked, 0 pixels change away
from the body, 0 on the ledge. Only the body, cut out by a hand-traced outline, moves. The ring the
body uncovers is repainted from the plate beside it (2 px wide, no stretching). Whole-pixel steps,
nearest pixels, no blur, no scaling. Rows move in bands whose seams sit on the calmest rows.
At rest the picture equals `judge_base.png` pixel for pixel.

Each GIF: today (left) | new (right), 360x640 each (the page's size), 10 fps.

| file | period | what moves |
|---|---|---|
| `judge_A_lean_forward_today_vs_new.gif` | 8 s | shoulders and hand sink 3 px, head follows 1 px later and 1 px further, then back |
| `judge_B_sway_today_vs_new.gif` | 8 s | torso slides 2 px each way, drops 1 px at each end, head follows late the other way |
| `judge_C_chest_breath_today_vs_new.gif` | 6.8 s | chest and shoulders rise 2 px, head follows late, feet and ledge still |
| `judge_D_gestures_today_vs_new.gif` | 14 s | quiet breath; head tilts (top 2 px sideways); the brass censer on its chain swings |
| `judge_idles_extreme_poses.png` | | the two ends of each idle |

Limits: "nearer = larger" cannot be done in whole pixels without scaling, so A sinks and leans (a sprite
re-drawn 4 px larger would need a PixelLab call, not requested). A finger tap on the ledge needs the hand
cut into fingers: not done. Chains: only those on the body swing, 0.8 s a frame; chains on the plate are still.
Today's version in the left half is my copy of the page's code (breath 6.8 s, chains 3 fps).
Script: `art/pixellab-cards-boosters/giantJ.py` (reads origin/main's `assets/visuals/colossus/`).
