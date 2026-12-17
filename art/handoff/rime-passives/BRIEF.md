# Rime passive icons (4), hand-off to UX-2 (lib/widgets/rime_passives.dart)

`brittle`, `rime_bite`, `glass_shards`, `absolute_zero`, each as `<name>_16.png` (16x16, flat, transparent, no diamond) and `<name>_32.png` (32x32, an exact nearest-neighbour 2x of the 16 on a 2x grid, for the tap sheet). Palette: Apollo, reduced to each glyph's own colours (6 to 12), hard alpha; run tool/png8.py on your side. Glyph 14 px with a 1 px margin.
Board `docs/art/boards/rime-passives.png` (the 16 above, the painted 32x32 source below; the painted 32x32 sources are in `art/pixellab-rime/raw/` if the tap sheet wants more detail than the 2x).
Honest read: brittle (an ice crystal with a crack) and glass_shards (a spiked star of shards) read well; rime_bite is a pale fang-like tooth, less clear; absolute_zero (snowflake in a circle) reads as a ring with a snowflake but its fine lines are muddy at 16.
Cost 7 gens (cap 7): 4 first tries, 3 re-draws (brittle, rime_bite, glass_shards). Calls in `art/pixellab-rime/jobs.json`, script `gen.py`.
