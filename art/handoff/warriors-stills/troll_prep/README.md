# Troll, second round (prepared free, nothing generated)
Plan for up to 4 generations (1 each, pixflux 64x64):
- init = init_tall_lean.png: the user's own goblin (south), recoloured to a stone grey-green skin, dark blue-black hair, grey-brown trousers, then stretched by hand (rows added in torso and legs, columns taken out of the body): a 54 px tall, lean figure with the goblin's head and ears. It is NOT the enlarged orc starter.
- prompt: prompt.json. Seeds 41-44; try A strength 170, B strength 120, C/D vary seed or wording of the face.
- Tattoos, tunic colours and the final grey-green are finished by hand after (original colours outside Apollo accepted for the skin).
Why it should do better than tries 1-3:
1. Tries 1-3 started from the orc starter scaled x1.3 with nearest: a chibi body (head a third of the height, hair mass, thick limbs) so PixelLab kept the chibi block; try 2 and 3 then drifted to a grey statue because the recolour was all grey. The new init has the proportions of the user's goblin (the drawing the user likes: realistic head size, long ears, thin arms) but tall and lean.
2. The init already has long ears lying back-and-out, a pointed face and the right outline style, so the model only has to restyle (tusks, tunic, hair tied back), not invent a body: strength 170 keeps the build, 120 lets it grow tusks and a tunic.
3. The colour in the init is already stone grey-green with the hair dark and distinct, so no more "all grey stone" result.
4. The prompt names the shape (long narrow face, ears lying back, lean) instead of "tall powerful", which pushed the earlier block.
Fallback if the face still comes out blocky: keep the best result's drawing and redo the head by hand on the goblin's head shape.
