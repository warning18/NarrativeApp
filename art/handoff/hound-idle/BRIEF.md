# Painted hound idle (pilot), for UX-2 beside the code breath

`plague_hound_idle_painted_west.png`: 9 frames of 60x60 (540x60), transparent, hard alpha, Apollo palette, facing WEST, the feet on the same baseline row as `assets/visuals/fighters/plague_hound_idle_west.png` (the painted frames come from that sprite padded to 64x64 and cropped back, so the registration is unchanged). Frame 0 is the current sprite.
- Loop: ping-pong 0, 1, 2 .. 8 then 7 .. 1 (16 frames) at 106 ms a frame = 1.7 s a loop, as the code breath. The painted motion: the chest rises and falls, the head dips and comes up, the ears and the tail twitch.
- Preview beside the current sprite: `docs/art/boards/hound-idle.gif`, frames `hound-idle.png`.
- Cost: 1 gen of the cap 4 (PixelLab animate_image, 8 frames, seed 6). If the user likes it, the same recipe makes the other foes at 1 gen each.
