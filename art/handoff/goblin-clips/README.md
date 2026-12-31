# Goblin clips (PixelLab, pixminimax custom text, one direction each, 72x72, never scaled)
Receipts (each "cost: 1 generation"): breath_back (north), breath_side (east, 9 frames stored), sit_down (east, 9 frames, words only, from the standing side still), seated_breath (east, started from the last frame of sit_down), breath_front (south). 5 generations in all. Walk: ../goblin-walk-final/.
Per clip: goblin_<clip>_strip.png (frames side by side), goblin_<clip>_x1.gif and _x6.gif, raw_<clip>/ (the raw frames, untouched), timing.json (frames, frame size, ms, feet_row).
Breaths and the seated breath are delivered there and back (frames 0..N-1 then N-2..1) so the loop has no jump; every frame is shifted so the lowest pixel is on one row (feet and seat fixed). sit_down plays once (140 ms a frame), no loop; the seated breath starts where it ends.
Not scaled, not hand-edited beyond the row alignment.
