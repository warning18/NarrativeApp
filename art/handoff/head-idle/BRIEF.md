# Head-animated idles for all 25 heroes: hand-off to UX-2

Approved by the user. They replace the head-locked idle, and the head lock is OFF for these (the head is meant to move).

- `<people>_<calling>_idle_head_east.png`: 9 frames of 48x48 (432x48), hard alpha, same canvas and feet row as the old east idle (`assets/visuals/heroes/anim/<people>_<calling>_idle_east.png`, 4 frames). Play the 9 frames as a loop (ping-pong 0..8..1 is what the previews use, about 130 ms a frame, to avoid a jump at the end); west is a mirror of east.
- What moves: the head nods a pixel, tilts a few degrees and comes back, the body breathes a little; the hero stays facing east.
- 25 files: human, elf, dwarf, orc, voidkin x warrior, mage, rogue, cleric, ranger. The orc warrior is the new basic_orc; the voidkin are the new adult set; the dwarf rogue is today's. Orc mage keeps its larger arm movement as is (user).
- Cleaned by code: detached specks removed, small bright motion specks above the head removed on elf warrior, dwarf cleric, voidkin warrior and cleric, orc mage; a stray 1 px light point may remain next to the head on a few frames.
- Previews: `docs/art/boards/head-idle-all-25.gif` (all 25), `head-idle-test-voidkin-rogue.gif`.
- No code, layout or id change from me.
