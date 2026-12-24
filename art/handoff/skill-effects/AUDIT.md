# Skill and spell effects on the new page: audit (Art, 24 Dec, by code, 0 gens)
Sheet: `docs/art/boards/skill-effects-today.png` (every style's strip, 8-9 frames, x2, on the dark stage colour; label = skills/spells using it, examples, frames, peak ink pixels, biggest box, mean brightness). Source: `skills.json` (169 skills) and `spells.json` (17 spells) on main: **every one has a `vfx` style** (29 styles used; no skill falls back). Each style has its own Apollo strip `assets/visuals/pixel_fx/vfx_<name>.png` (48x48, 8-9 frames) and a plan in `pixel_vfx.dart` (anchor (24,24) = the target, the arrow, volley, fireball and meteor fly from the caster first).
The strips are the same 48 px as the figures (44 tall), so at x2/x3 an effect is figure-sized.

| Style (skills/spells) | Strip | Verdict |
|---|---|---|
| radiance (14), heal (12), shout (12), shield (11), flame (10), stone_shield (10) | vfx_radiance/heal/shout/shield/flame/stone_shield | readable: big (36-48 px), bright, 9 distinct frames |
| arrow (9), void_rift (9), heavy_slash (8), poison (8), splash (7), frost (5), quake (4), drain (4), whirl (3), bolt (3), fireball (3), smoke (3), wind (3), mana (3) | vfx_* | readable |
| **slash (4)** | vfx_slash | **weak**: the shape is a small cream blob (36x38 box, 4 px of motion between frames); reads like a bird or an arrowhead, not a cut; it is the BASIC blow's look |
| **impact (6)** | vfx_impact | readable but soft: a pale ring that grows, no hard hit flash; the most seen blow |
| **pierce (8)** | vfx_pierce | **weak**: thin diagonal streak, 732 px peak ink, the smallest strip after the thin status ones |
| **claw (3)** | vfx_claw | weak: dark red scratches (brightness 55), low contrast on the dark stage |
| **volley (3)** | vfx_volley | weak: dim (57), small arrow bundle; reads as one arrow |
| **meteor (2)** | vfx_meteor_proj | weak: small dark rock (756 px), the fall is the effect; low contrast |
| **shadow (8)** | vfx_shadow | weak-ish: a dim violet cloud (brightness 57) on a dark stage; right for Shadow, hard to see |
| **holy_fire (6)** | vfx_holy_fire | narrow (28 px wide): reads as a flame, not as holy; needs width |
| lightning (5) | vfx_lightning | readable, thin bolt (792 px) |
| stun, weaken, miss (system) | vfx_stun/weaken/miss | thin and small on purpose (171-261 px peak ink); fine as status marks |
| crit, phase (system) | vfx_crit/phase | readable |

## Where it lands
The plans anchor the strip's pixel (24,24) on the target for the bursts, and fly the arrow, volley, fireball and meteor from the caster to the target first. I could not run the page, so **UX-2 must check that the anchor is the target's centre for foes of 48, 60 and 64 canvases (the figure centre is not the canvas centre: feet rows 44 to 59) and that every effect is drawn above the figures** (the Descent giants and tall foes are the risk).

## What I improved by code (picture first, `art/handoff/skill-effects/`)
The three BASIC blows, seen the most: `fx_slash_v2_8f.png`, `fx_pierce_v2_8f.png`, `fx_impact_v2_8f.png`: 8 frames of 64x64 (centre (32,32)), dark outline, bolder, cream-gold, with sparks. Before/after: `docs/art/boards/basic-blows-before-after.png`. Next in line if you agree: claw, volley, meteor, shadow, holy_fire (brighter and wider, by code).
