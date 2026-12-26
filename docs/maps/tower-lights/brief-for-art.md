# Brief for Art: two clean plates for "the tower lights up"

Prepared for the Manager. Nothing is to be generated until the user says yes
and the Manager relays the batch. The mock-ups in this folder were made by
cutting and recolouring existing plates; these plates replace that.

Guides: `brief-tower-layout.png`, `brief-descent-layout.png` (existing plates
dimmed, boxes at 4x; positions are guides, not pixel-exact demands).

## Common to both

- Size: 180 x 320, the size of every Tower plate. The game lays it full
  screen with nearest-pixel scaling (x2.6 on a 384 x 832 phone), so a phone
  shows only x 16 to 164: nothing that matters outside.
- Top 22 rows lie under the title bar: stone only, no window, no lamp.
- Palette: Apollo (`docs/art/palette-apollo.md`), as `plate_c3.png` and
  `descent_rootstair.png` already are. Stone in the grey/ink and blue rows
  (090A14 10141F 151D28 202E37 394A50 577277, 172038 253A5E); fire in
  7A4841 CF573C DA863E DE9E41 E8C170, hot core F2C14E / FFF6E0.
- No text, no figure, no sky. Same camera and style as the plate it replaces.
- Each plate comes twice: **all dark** and **all lit**, pixel-identical
  outside the windows or lamps. The game cuts each light from the lit plate.
  The other states (amber warden, white giant, ember, red) are recoloured in
  code from the lit one, so a lit window needs clear light and dark values
  inside, not a flat fill.

## 1. The tower front (replaces the use of `plate_c3.png` for this view)

- **30 equal windows**: 10 rows of 3, same arch, same size, same spacing.
  Lit area about 10 x 14 inside a stone frame; box about 14 x 18.
  Columns centred near x 63, 90, 117; rows every 24, the lowest row's box
  at y 242 to 260, the highest at y 26 to 44.
- Floors run left to right, bottom to top: floor 1 bottom left, floor 30 top
  right. **Floor 2 is a window**, not the door.
- **No empty bay**, no larger middle arch, no figure in a window.
- The **door** sits under the lowest row (about x 80 to 100, y 266 to 296),
  closed, dark; the path below it (y 296 to 320) is where the hero stands.
- In the dark plate every window is unlit and nothing else on the front
  glows (no candles, no side lanterns between the columns). The two wall
  lanterns at the top corners may stay.
- Nice to have, not needed: windows of floors 5, 15, 25 and 10, 20, 30 may
  carry a small stone mark (a keystone) so wardens and giants read even dark.

## 2. The Descent's stair (replaces the use of `descent_rootstair.png`)

- The same root stair, same greens (19332D 25562E 468232 75A743).
- **24 lamps drawn in**, one for each depth, hung along the stair from the
  top (depth 1) to the bottom (depth 24), evenly spaced, none hidden by a
  step, none outside x 20 to 160, none in the top 22 rows or the last 12.
- One lamp design, about 8 x 12 with its hook, like the hanging lamp of
  `descent_gardener.png`. Depths 6 and 18 (warden gates), 12 and 24 (the mid
  boss and the heart) may be one size larger.
- Dark plate: lamps unlit, cold metal. Lit plate: all 24 burning, with the
  small pool of light each throws on its step.

## Count and what Maps does with them

Four images: tower dark, tower lit, stair dark, stair lit. If two matching
versions are hard to get from one prompt, the lit one alone is enough: the
dark one can be made from it in code, as the mock-ups did.

Open, for the user: a blue sky behind the tower for a win would be a fifth
image (the front seen with sky above it); not asked here.
