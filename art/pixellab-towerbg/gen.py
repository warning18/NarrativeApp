"""Tower backgrounds test: 180x320 plates (pixflux, Apollo forced, 1 gen a try) and transparent props. python3 art/pixellab-towerbg/gen.py <key> <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
S="dark grey and blue-grey stone, pixel art, seen straight on from the front in one-point perspective, a flat empty plain stone floor across the whole bottom fifth of the picture, calm and uncluttered in the middle band, no characters, no text, "
M="dark medieval fantasy megastructure, enormous old masonry, iron bracing, hanging lanterns and cold far-off light, crushing scale, pixel art, dark grey-blue stone, a wide flat empty stone ledge across the whole bottom fifth of the picture, calm uncluttered middle band, no characters, no text, "
PL={
'corridor_m':(180,320,False,M+"a very long narrow stone corridor receding into darkness with iron-banded arches every few steps and one lantern per bay, tight low space, straight-on view"),
'shaft_m':(180,320,False,M+"seen from the side across an immense vertical void, a thin stone bridge and a stair crossing it high up, colossal masonry walls on both sides going up and down out of sight, tiny lanterns, cold light from far above"),
'closed_cell':(180,320,False,M+"a close view of a sealed stone chamber with walls all round and a low ceiling, a heavy iron-banded door, one lantern on a chain, iron rings in the wall, straight-on view"),
'closed_vault':(180,320,False,M+"a closed round vault, walls all round with deep arched niches and stacked iron grilles, a huge iron ring chandelier hanging from the dark ceiling, straight-on view"),
'huge_up':(180,320,False,M+"a huge hall seen from a very low angle looking up, colossal masonry columns and iron-braced arches rising out of sight, tiny lit windows very high up, a pale shaft of light far above"),
'huge_down':(180,320,False,M+"seen from high looking down over a stone ledge into an enormous square void, stone stairs spiralling down along the walls, rows of tiny lanterns far below, a bottomless depth"),
'huge_side':(180,320,False,M+"a far side view of a vast hall, a very long stone bridge and a stair crossing the whole width high above, colossal pillars in the haze behind, tiny windows glowing, the ledge in front is wide and flat"),'corridor':(180,320,False,S+"a very low narrow vaulted stone corridor receding to a small far door, a ceiling hung with iron pipes, one hanging lantern per bay casting small pools of light, tight claustrophobic space"),
'shaft':(180,320,False,S+"an impossibly vast vertical shaft, a bottomless dark void stretching up and down, tiny stair fragments and platforms hanging in it, rows of small distant lit windows far above and far below, immense scale, the floor ledge in front is a narrow stone landing"),
'shaft2':(180,320,False,S+"an enormous vertical stone shaft seen from the bottom, a gigantic stone staircase flight with a stone rail climbing diagonally up the far wall into darkness, columns of small lit windows running up both walls, a pale haze far above, huge scale, the ledge in front is a wide flat stone landing"),
'bigstair':(128,128,True,"pixel art, transparent background, a huge straight stone staircase flight seen from the side rising diagonally from lower left to upper right with a stone balustrade, many steps, grey stone, one prop, no background"),
'spiral':(96,96,True,"pixel art, transparent background, a stone spiral staircase seen from the side, grey stone steps winding around a central column, one prop, no floor, no background"),
'broken':(96,96,True,"pixel art, transparent background, a straight stone staircase flight seen from the side with a missing gap of broken steps in the middle and rubble, one prop, no background"),
'bridge':(96,96,True,"pixel art, transparent background, a stone staircase bridge seen from the side, a flight of steps spanning a gap on slim arches with a rail, one prop, no background"),
'pipes':(180,160,True,"pixel art, transparent background, a dark silhouette of many thick industrial pipes and valves running vertically and bending, three dark tones only, no lighting, for a background layer"),
'windows':(180,160,True,"pixel art, transparent background, rows of small distant lit square windows in a dark wall silhouette, small warm pale lights, dark three-tone silhouette for a background layer"),
'bedrolls':(32,32,True,"pixel art, transparent background, two rolled up sleeping bedrolls lying on the ground, grey and brown cloth, small prop"),
'cairn':(32,32,True,"pixel art, transparent background, a small stack of grey stones forming a cairn, small prop")}
k=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 7
w,h,nb,d=PL[k]
r=A.call('create_image_pixflux',{"description":d,"width":w,"height":h,"no_background":nb,"color_image_base64":b64(pal),"outline":"single color black outline" if nb else "lineless","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-towerbg/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
