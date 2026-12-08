# Elf variety: options

The five elves look alike (same dark hair, same build). Nothing generated for this note.

## A. Recolour only (0 gens)
Mock: `docs/art/boards/elf-recolour-mock.png` (script `art/pixellab-hero-doll/elf_recolour.py`, frames in `art/pixellab-hero-doll/elf_recolour_mock/`).
Hair and cloth hue per calling: warrior auburn/brown, mage silver/indigo, rogue raven/green, cleric white-gold/blue, ranger blond/teal.
- Feasible in code: the same swap runs on every frame (idle, walk) with no PixelLab call.
- Limits: shapes stay identical (same hair cut, same silhouette). The swap is rough on long hair below the head zone (warrior and cleric tails stay dark, the cleric's tunic shading is noisy); a cleaned version needs a hand-tuned mask per figure (0 gens, more code time).
- Runtime option for UX: apply the swap as a per-calling palette in the build tool.

## B. Regenerate 2-3 elves with a different look
Per calling: dress frame 1 + turntable (8 dirs) 1 + idle 1 + walk (skeleton-v3) 3 = about 6 gens; with retries about 8.
2 callings: 12-16 gens. 3 callings: 18-24 gens. Varies hair cut, skin, outfit silhouette. Idle faces must stay consistent (head locked to frame 0).

## C. Mix
Recolour all five (0 gens) and regenerate the weakest (rogue or ranger): 6-8 gens.

Recommendation: C. Nothing is generated before the Manager's go and a cap.

## Status (5 Dec 2026)
On hold, no generation. The user's real concern is the hero choice screen (pick the people first, then see the callings drawn as that people); UX draws it. These options stay on file in case the elves still look alike on the new screen.
