# Foe family banners (10), plain, animated: hand-off to UX-2

`banner_<family>_anim.png`: 9 frames of 64x96 (576x96), transparent, hard alpha, Apollo palette (each family's frames use the colours of its own still, so there is no colour flicker); `banner_<family>_still.png` is frame 0 alone. Families: beast, undead, outlaw (flag on a pole), warden, cultist (flag on a pole), construct, giant, void, angel, demon. Plain: no clan sign painted (the user: the sign is the shadow of the coming foe or boss, which you overlay in code on the middle of the cloth, left free).
- Loop: ping-pong 0..8..1 (16 frames) at 130 ms a frame (about 2 s), a slow cloth sway in a draught by the fire; the crossbar or pole stays still.
- Colours per family (your brief): beast tan hide, undead grey shroud with a small skull on the crossbar, outlaw ragged red, warden steel grey with gold trim and a gold cross at the tip, cultist purple with a gold crescent at the hoist, construct iron grey with rivets, giant brown hide, void black with magenta edge lines, angel white and gold, demon crimson with a scorched hem.
- Honest notes: the sway is subtle on most; the void's hem warps more (fits it); the construct is low-contrast on dark floors.
- Preview: `docs/art/boards/foe-banners-animated.gif` and `.png`. Cost: 14 (stills) + 10 (animations: 1 each) = 24 of the 36 cap.
