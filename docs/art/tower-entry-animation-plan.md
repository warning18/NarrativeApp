# The Tower's "Would you like to enter?" animation: a plan (7 Dec 2026, no generation)

User note 24: the entry page becomes one question with a centred button; pressing it plays an animation of entering the Tower, ending on the character choice; drawn with PixelLab where possible, the rest code (UX-2). Screenshot: `docs/feedback/tower-entry-page.jpg` (Manager's branch): today the page is the Tower's hall backdrop (band 1) with snow and the climb and band buttons.

## Principle: PixelLab stills, code does the motion
PixelLab animation of a full-screen scene would cost a lot and drift in colour; stills at 180×320 are cheap and clean (1 gen each, the same density as the Tower's plates, drawn ×2). So the animation is a few key plates that code tweens: a camera push (scale), a stepped dissolve (dithered, on whole pixels), a light bloom, the existing snow, and a fade.

## Shot list (about 3.4 s, 12 fps look on whole pixels)
| # | Shot | Time | Art | Code |
|---|---|---|---|---|
| 1 | The Ashen Tower at night, from the foot: a great double door shut, red banners, a lantern, snow | 0 to 0.8 s | **new plate A: door closed** | slow push-in (scale 1.0 to 1.1), snow |
| 2 | The doors part, a warm light spills out | 0.8 to 2.0 s | **new plates B (ajar) and C (open)**, img2img from A so the stone matches | stepped dissolve A to B to C, a light bloom on C |
| 3 | The camera goes through the door into the light | 2.0 to 2.8 s | none | push-in to scale 1.6 on C, the bloom grows to cream |
| 4 | The light fades to the hall (the Lower Stairs plate, band 1) and the character choice | 2.8 to 3.4 s | none (the existing band 1 plate) | dissolve from the bloom to band 1, then the choice appears |
Optional (+0 gens): the hero's walk strip (existing) crosses the foot of shot 1 toward the door.

## Sizes and frames
Three plates 180×320 art px (drawn ×2.29 on a 412 wide phone, as the Tower plates), the Tower's palette (the 17 ink colours: Apollo greys and reds, the paper pair), warm light from the amber/red of the Tower (no new colours: the door light is the paper cream E7E1CD and the red). All other frames are generated at run time by code.

## Cost
- **Option A, 2 plates (closed, open):** 2 gens, about 3 with retries. The dissolve goes straight A to C.
- **Option B (recommended), 3 plates (closed, ajar, open):** **3 gens, about 5 with retries.** A smoother opening.
- **Option C, 4 plates (add a threshold looking in at the hall, brighter):** 4 gens, about 6 with retries; adds a richer step inside but the hall is already band 1.
- Everything else (push-in, dissolve, bloom, snow, fade, the question and button): code, 0 gens (UX-2).
- Before any call I need the user's go and a cap (suggested: 6).
