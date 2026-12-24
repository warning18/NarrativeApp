# Hit effects for the normal fights (Art -> UX-2, 24 Dec, by code, 0 gens)
Existing strips in `assets/visuals/pixel_fx/` (9 frames of 64x64 unless noted; 96x96 for burst, dust, blade, frost, lightning, void; `vfx_*` are 8 frames of 48x48), reuse these:
| Need | File |
|---|---|
| impact star | `fx_impact` (9f 64) |
| slash | `fx_slash` (white), `fx_heavy_slash` (fire) , `vfx_slash`, `vfx_heavy_slash` |
| pierce | `fx_pierce`, `vfx_pierce`, `fx_arrows` / `fx_volley` |
| crit burst | `vfx_crit` (8f 48), `fx_burst` (9f 96, fire burst) |
| magic burst by element | fire `fx_element_fire` (16f 64) or `fx_burst`/`vfx_fireball`; frost `fx_frost`/`fx_element_frost`; lightning `fx_lightning`/`fx_element_shock`; water `fx_splash`; wind `fx_wind`; void `fx_void`; light `fx_radiance`; earth `fx_quake`/`fx_ground_crack`; electricity `vfx_zap` |
| shield (raised) | `fx_shield`, `vfx_shield`, `fx_stone_shield` |
| heal | `fx_heal`, `fx_aura_heal`, `vfx_heal` |
| poison | `fx_poison` (the bubbling mass), `vfx_poison` |
| miss, stun, weaken | `vfx_miss`, `vfx_stun`, `vfx_weaken` |
| dust (ground, earth mound) | `fx_dust` (96) |
New here (drawn by code, Apollo-like colours, transparent PNG, frames side by side):
- `fx_shield_clang_6f.png`: 6 frames of 64x64, the flash star and gold/steel sparks when a blow rings on a shield; play once at ~12 fps on the shield's face.
- `fx_poison_drip_6f.png`: 6 frames of 32x64: a drop forms under a ragged lip at the top, falls and splashes at the bottom (purple stain at the end); loop on a poisoned foe, or place at its mouth.
- `fx_fall_dust_6f.png`: 6 frames of 64x32: a small grey dust puff at a foe's feet when it falls; the impact point is at the bottom centre (32,26). The bigger ones for the giants are in `art/handoff/colossus/fx/`.
