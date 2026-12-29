# Void Sovereign (void_sovereign): slow breath + glowing stairs (0 generations, by hand)

He already stands (arms down): no pose redrawn.
`void_f00..f12.png` (180x320; replace hollow_base + stairs + glow + head/mask) + `timing.json` (14 s loop, 100 ms step) + `void_sovereign_breath_360x640.gif`.
Moves: shoulders, chest and arms 1 px every 7 s (head follows 0.14 later; hands and legs nearly still), the glow of the stairs inside his hollow chest follows the breath (5 levels).
The sky and clouds seen through his chest and between arm and body are plate and never move. The smoke around the legs (old sand-column strip) is left as a still: it is weather of the plate; the old mask-shift and arm-strike layers are untouched by this (the strike stays code).
Proof (every step vs the first): 0 pixels change outside the body outline (+1 px); at most 192 on the 1 px rim where his own outline moves. Body mask by colour (flesh/dark vs sky) + the head polygon; script `art/pixellab-cards-boosters/giantV.py`, `giantVanim.py`. Stills/numbers checked, not playback.
