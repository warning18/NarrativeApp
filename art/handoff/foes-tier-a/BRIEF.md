# Tier A foe fight sprites (5), hand-off to UX-2

`<foe_id>_idle_west.png`, one frame facing west, PNG8 indexed with transparency, hard alpha, 1 px dark outline, per-foe palette (9 to 33 colours, not Apollo-snapped):
- `catacomb_ghoul`, `bone_sexton`, `drowned_pilgrim`, `hollow_reflection`: 48x48, **feet on row 45** (as the live 48 px figures).
- `void_hound`: 60x60, **feet on row 57** (as the live plague hound; the same pose, so reuse its frame size, foot inset and scale).
Made by img2img from a live sprite's pose (so the stance and scale match), re-skinned: ghoul from sedge_returned, sexton from inquisition_warden, pilgrim from inquisition_penitent, reflection from sedge_returned, hound from plague_hound. Board beside the live figures: `docs/art/boards/foes-tier-a.png`. Honest notes: the sexton holds his spade low (barely readable) and the pilgrim stands in a puddle that is part of the sprite; the reflection is a pale blank face in a grey cloak.
Cost: 8 PixelLab gens (4 stills first try, 3 re-draws, hound 2; plus 1 wasted on a character try that came out floating, not used). Heal aura redraw (code, below) 1 wasted gen. Batch 3: 11 of the cap 13.

# Heal aura (redraw)
`art/handoff/auras/fx_aura_heal.png` replaced (864x96, 9 frames of 96x96, same three tones, hard alpha, loop period 9, bottom-anchored): thin soft falling streaks, low density, tiny sparkles, a dithered ground glow. Drawn by code because PixelLab returned only a floor ellipse for this subject (1 gen spent). The previous strip is kept as `fx_aura_heal_old.png`. Preview `docs/art/boards/aura-heal-redraw.gif` and `.png`.
