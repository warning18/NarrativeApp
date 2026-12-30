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


## Update after UX-2's brief (sizes 16 and 40, folder per skill)
- **Sizes**: 40x40 for the card (pixflux, 1 gen, area ok) and 16x16 for the die face and the row. `create_image_pixflux` refuses 16x16; the 16 px native route is `create_image_pixen` (16/20/24/28 squares, also 1 gen). Plan: the 40 px by PixelLab; the 16 px made by me by hand from the 40 px (free, redrawn on the 16 grid, 1 px ink, tested on a die tile at 1x); a PixelLab 16 px try (pixen, 1 gen each) only for the ones that do not read, inside the cap.
- **Quote**: 15 pictures x 1 try = 15, retries at most 1 more each = 15, **cap 30 including retries and any pixen 16 px try**; expected 15-22.
- **Prompts** (common tail: `, pixel art game skill effect, dark 1 px ink outline, no symbol, no diamond, no border, no frame, no text, transparent background`; forced palette Apollo; size 40x40, `no_background`):
1. Strike: `a long thin steel sword cutting down-left to up-right with a pale blue curved cut arc behind it`
2a. Heavy Blow hammer: `a huge steel war hammer head at the bottom smashing the ground, wooden handle going up, a swing arc above, cracked grey stone and a few flying shards, the hammer head is the biggest shape`
2b. Heavy Blow sword: `a broad heavy steel sword with a dull red hilt coming down at a slant and biting into the ground with cracks, blade twice as wide as a normal sword, no ring no plinth`
3. Shield Bash: `a round steel shield seen three-quarters thrust to the right, speed streaks behind it, a burst of orange sparks at its leading edge`
4. Warcry: `a shouting open mouth with dark red inside and three orange and yellow sound-wave arcs bursting to the right, no megaphone`
5. Bulwark Stance: `a large wooden tower shield with grey iron bands held up, two blows glancing off it with white slash marks and sparks, brown wood, no plinth no tombstone`
6. Guard: `a blue heater shield with a round boss and a chevron, a small bright flash on one top corner where a blow was stopped, no cross`
7. Resolve: `a warm gold glow rising with a small red heart in it and tiny lights going up, no medical cross, no pot`
8. Channeling: `a steel pen nib drawing up a blue drop that climbs off its tip, not a bomb not a flask`
9. Prayer: `pale gold light rays coming straight down onto two joined hands with warm cream skin, readable as hands`
10. Backstab: `a short dagger coming out of a dark violet shadow with a red slash across its path, dark mass and red, short blade`
11. Aimed Shot: `one arrow flying up-right with two or three speed streaks and green fletching`
12. Holy Light: `a soft beam of pale gold and cream light falling from above onto a glowing spot with a few sparkles, fading at the top, not a sun not a bell`
13. Fireball: `a ball of rich fire with flames and a comet tail to the upper left`
14. Arcane Missile: `a blue energy dart with a short trail of sparks pointing up-right`
- Test: on a 16 px die tile no two look alike (checked on a contact sheet before hand-off). Hand-off: `art/handoff/skill-pictures/<skill>/{16.png,40.png}`.
