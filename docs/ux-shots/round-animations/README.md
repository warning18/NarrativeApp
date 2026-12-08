# Die and skill animations: today and proposals (UX-2, 384 wide)

`animations-board.png`: key frames (the times are under each row's title); `gifs/`: every animation as a GIF (stage 384 x 300, the fight's hero lower left and the foe upper right; the die rows are the fight board's dice tray for today, and a motion study on the same plate for the proposals, a stand-in cube for the die).
"Today" is the real effect code (the VFX layer) on this stage; the proposals are code prototypes (not in the game).

## What today does
- Basic attack: a small cross over the foe, the hero does not move, a small number. Little weight.
- Arcane Bolt: no bolt in flight; a flash star on the foe. The hero does nothing.
- Fireball: a good projectile and burst; no anticipation, no knockback.
- Die: it falls in tumbling, lands, a red ring pulses. It does not bounce or settle.

## Proposals (Apollo palette: red A53030, orange DA863E, gold E8C170, core F2C14E, pale blue A4DDDB, cream FFF6E0; squares and rings only, no lines on a hit)
Each follows: anticipation, release, flight, impact, follow-through.

BASIC ATTACK
- A, lunge (1.0 s): the hero crouches 200 ms, dashes to the foe in 120 ms, a pixel crescent sweeps the foe at contact, a 2-frame hit flash, a knockback of 12 px, a light shake (2 px, 4 frames), cream/gold sparks, the number pops (x1.45 then settles) and rises; the hero walks back.
- B, hop and chop (1.0 s): a small hop forward with the weapon tilted back, a chop, a pixel star on the foe, a 7 px knockback, a 1.5 px shake. Gentler, for the light attacks.

ARCANE BOLT
- A, quick zap (1.0 s): a spark gathers in the hand (140 ms), the bolt crosses in 160 ms with a 6-pixel trail, a flash, a ring of 10 pixels, sparks, a 6 px knockback.
- B, charged arc (1.1 s): a longer charge (300 ms) with two orbiting dots, a zig-zagging bolt with a 10-pixel trail, a blue flicker down the foe, a ring, a 3 px shake.

FIREBALL
- A, lob (1.3 s): a flame grows in the hand (200 ms), the ball arcs high with an ember trail, an explosion of three rings (red, orange, core) and embers that fall, a scorch glow fading on the floor, a 12 px knockback, a 3 px shake.
- B, straight and growing (1.2 s): a quick charge, the ball flies straight and grows from 10 to 24 px, a bigger flash, embers that rise, a 17 px knockback, a 4 px shake.

DIE (kept in step: the result glow ends when the hero's anticipation starts)
- A, toss, two bounces and a glow (1.2 s): thrown up from the hand, falls, squashes on landing, bounces 38 px then 14 px, a wobble, then a gold ring and glow on the result face. The shadow shrinks with the height.
- B, roll, one hop and a glow (1.1 s): slides in from the hero spinning, slows with dust, one 16 px hop, a squash, a gold ring and glow.

## Cost and Reduce Motion
Everything is code only (new timings and shapes in the VFX layer, `lib/widgets/combat_vfx.dart`, `lib/combat/skill_vfx.dart`, with hooks for the hero's motion in `fight_effects.dart`); no painted frames are needed. Painted frames from Art would only improve: the slash crescent, the bolt's zig-zag, the fireball's explosion; not asked yet.
Reduce Motion, for all: no hero lunge or hop, no shake, no knockback, no flight: the effect appears on the foe (a 150 ms flash and the shapes at their final size, still), then the number fades in; the die lands at once with a still gold ring.
