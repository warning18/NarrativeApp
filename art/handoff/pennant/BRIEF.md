# Burning pennant (Enter Battle), hand-off to UX-2

- `pennant_strip.png`: 1440x32, 8 frames of 180x32, PNG8 Apollo, hard alpha. Rows 0-8 are the flame band (the top transparent band is for flames), rows 9-31 the cloth. Left and right caps are 10 px wide and pixel-identical on every frame; the right cap has a swallow-tail notch. The middle (x 10..170) stretches; its flame edge is periodic so it tiles horizontally. Cloth is identical on every frame, only the flames move. Frame 0 doubles as the still (`pennant_still.png`).
- `pennant_pressed_strip.png` / `pennant_pressed_still.png`: darker, dimmer variant by code.
- Draw at 2x (52 px tall nine-slice in PixelButton) with 10 px caps; slice at 10 / 170.
- Test: `docs/art/boards/pennant-test.gif` ("Enter Battle" + cross on the fight background).
- Cost: 2 PixelLab gens (still 1, animation 1). Built by `art/pixellab-pennant/assemble.py`.
