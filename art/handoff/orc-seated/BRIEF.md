# Seated orcs for the Tower bonfire scene (user: "Go for orc")

- `orc_<calling>_sit_east.png`: 9 frames, 64x64 each (576x64): frame 0 = standing (the current east doll), frames 1-8 = sitting down; play once, then hold the last frame.
- `orc_<calling>_seated_east.png`: the seated pose alone (frame 8).
- Facing east (toward the fire on the right). Transparent background, hard alpha, hero palette, no ground plate. The standing figure sits at x 8..55, y 12..59 of the 64 canvas (the 48 px doll centred, offset 8/12).
- Idle while seated: a 1 px vertical bob (2 frames up, 2 down) by code is enough.
- The bonfire (`art/pixellab-bonfire/final/bonfire_loop.png`, 8 frames of 64x64) goes beside it. Preview: `docs/art/boards/seated-orc-<calling>.gif`.
- Warrior = the new basic_orc warrior; the other four are today's orc callings.
