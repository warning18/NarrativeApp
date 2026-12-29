# Blank Judge standing: free hand-made version v2 (0 generations)

`judge_standing_free_v2_180x320.png` (+360x640). From the present drawing, only existing pixels (same palette):
reaching arm gone (right half mirrored onto the left below the shoulders; left shoulder is the mirror of the good right one); arms pulled 4 px toward the body;
the middle is a plain robe with a centre fold, one chain and a sash line (the pale pommel shape is gone); one censer (the mirrored one and the doubled pendant painted out);
the pale strip beside the chest removed; the ledge is the original, row for row; head and shoulders raised 3-4 px (the plate behind repainted), so he stands taller.
Limits: the lower robe is still blocky where two cloth sources meet; the hands are the two hanging gauntlets. This is the init for PixelLab once the purchase is allowed (max 12).
Scripts: `art/pixellab-cards-boosters/standJ2.py` (v2), `standJ.py` (v1).

## v3 (free): robe painted by hand
`judge_standing_free_v3_180x320.png` (+360x640): below the necklace the robe is painted as long vertical folds in 4 tones of the picture's own dark cloth (+ lit edges), flaring to the hem,
fading in from the chest cloth; no copied block, no sash cut, one chain, centre kept. v2 was re-saved with the left censer/pendant remnants and a window notch cleaned. Script: `standJ3.py`.
Price of the PixelLab step (read from `help`, not bought): `inpaint_image` on 180x320 = 10 generations per call (9:16 band, up to 192x344); `inpaint_image_pro_flash` max 256 px so a robe crop (<=112 px) = 6, (<=96 px) = 5 per call;
`create_image_pixflux` with the picture as init = 1 per try (then only the robe pasted back by hand).

## v3 final + still animation (free)
Chest-left notch fixed (mirrored contour of the right side, no brass leftovers); the robe now runs straight behind the stones (ledge pixels untouched).
`anim/`: `judge_stand_f00..f08.png` (180x320) + `timing.json` (24 s loop, 100 ms step, `sequence`) + `judge_standing_breath_360x640.gif`:
two slow breaths (7 s each, 1 px: shoulders and robe rise, head follows 0.9 s later and less), 5 s of full stillness after each, the centre chain's links moving 1 px (4-7 s, 16-19 s).
Checked by numbers: the plate and the ledge never change (0 px); the rest frame equals the still. Script: `art/pixellab-cards-boosters/standJanim.py`. Nothing sent to UX-2.

### Background check, whole picture (v3 anim, second pass)
The body mask now follows his outline (the wall left of the arms, x<8 and x>171, and the pale wall seen between arms and robe are plate and no longer move).
Over all 240 steps, compared with the still: 0 pixels change outside the outline (+1 px); 0 pixels change anywhere in the plate that does not touch his outline (wall lines at both edges included);
at most 169 plate pixels change, all on the 1 px rim where his outline itself moves 1 px (the edge of the body, uncovered and covered). Ledge 0.
