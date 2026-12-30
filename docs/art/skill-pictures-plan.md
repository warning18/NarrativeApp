# Skill pictures drawn with PixelLab: plan and quote (nothing bought)

**What**: the skill's effect in action (motion, impact, light), no diamond symbol, transparent background, Apollo palette, readable on the cream card and at 16 px on a die. First batch: 14 skills, Heavy Blow in two versions, so 15 pictures. UX-2 sends one line per skill; the prompts for the other 14 are written from those lines with the template below.

## Method
- Tool: `create_image_pixflux`, text only (no init image: an init copies it), `no_background=True`, forced palette `art/pixellab-stats/apollo_forced.png` (Apollo + the two bright cores), `outline="selective outline"`, `shading="medium shading"`, `detail="medium detail"`, `text_guidance_scale` 8.
- Size: **64x64** per picture (multiples of 4, 1 generation at any size up to 400). At 64 px the effect has room for motion lines and light; the 16 px die version is made by me by hand (area downsample, palette snap, 1 px ink re-drawn on the silhouette, checked on a die at 1x), free. A 32 px native try only if a 64 px picture does not shrink well.
- One call = **1 generation** (read in the tool's help; the receipt shows the exact line; I read it after the first call and stop if it differs).
- Post: remove stray pixels, check the transparent background, snap to Apollo (`tool/apollo_remap.py` style), proof sheet on the cream card (#FFF6E0) and at 16 px on a die, 3-4 pictures to a sheet. Hand-off files in `art/handoff/skill-pictures/` (64 px and 16 px); nothing into `assets/`, UX wires.
- Picture first: after the first 3 (Heavy Blow x2 + one more) I show the sheet and wait for the Manager's word before the other 12.

## Prompt template (a line from UX-2 fills the effect)
`pixel art game skill effect, {EFFECT in action: what moves, what is hit, the light}, dynamic motion, impact burst, bright core with dark ink edges, no symbol, no diamond, no border, no frame, no text, no character, transparent background, muted dark fantasy colours`
Colour by type (the card rule): the effect keeps its own natural colours inside Apollo (steel greys with orange sparks for blows, blues for cold/water, greens for nature, purples for void, reds for fire/blood); the card colour is applied by the card, not the picture. Gold only for the legendary.

## Heavy Blow, two versions
- **A, war hammer**: `pixel art game skill effect, a huge war hammer smashing the ground, cracked earth radiating from the impact, flying rock chips and dust, orange sparks at the head, motion blur streaks above the swing, no symbol, no diamond, no border, no frame, no text, no character, transparent background`
- **B, broad sword**: `pixel art game skill effect, a broad heavy sword biting deep into the target in a diagonal slash, bright steel flash along the edge, sparks and a shock ring at the point of impact, motion streaks behind the blade, no symbol, no diamond, no border, no frame, no text, no character, transparent background`

## Quote
| item | generations |
|---|---|
| 15 pictures, one try each | 15 |
| retries, at most one more try per picture (the cap) | 15 |
| **Cap, retries included** | **30** |
Expected: 15 to 22 (most pictures need one try, a third need a second). Stop rule: if a picture is not right after 2 tries it is drawn by hand from the best try (free) or I ask. No call before the user's own yes; if my check asks for permission, I ask in my session.
