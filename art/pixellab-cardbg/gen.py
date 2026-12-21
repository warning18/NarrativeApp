"""Tower card backgrounds 96x64 (pixflux, Apollo forced, 1 gen a try). python3 art/pixellab-cardbg/gen.py <key[:seed]> ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-cardbg/ink4_palette.png').convert('RGBA')
T="pixel art texture seen straight on filling the whole picture edge to edge, the centre plain calm and low contrast so an emblem can sit on it, the character and detail only at the edges and corners, flat, no objects in the middle, no text, "
P0={'skill':T+"an old sheet of parchment paper, warm cream and khaki, curled and torn edges, faint ink stains and a few small brown spots near the corners",
'gear':T+"a worn mid-tone tan and warm brown leather hide, light enough that dark ink shows on it, stitched seams and a few small brass studs along the edges only, scuffs at the corners",
'potion':T+"an apothecary cloth of pale sage green linen, the whole middle completely empty and plain, with only a few small dried herb sprigs and drops tucked at the extreme corners, very faint ring stains",
'die':T+"a worn bone-coloured dice tray lined with dark felt, small scratched pips and chips at the corners",
'spell':T+"a dark violet inked page, faint ruled lines and tiny star marks and ink blots at the edges",
'purse':T+"a rough brown burlap sack cloth with coarse stitched edges and a faint round coin stain in one corner"}
INK="in only cream, khaki and dark slate grey and black, no other colour, "
P={'skill':T+INK+"an old sheet of parchment paper, cream with khaki curled and torn edges and faint slate ink stains near the corners",
'gear':T+INK+"a worn khaki leather hide, stitched with dark slate thread along the edges, small round studs in the corners, scuffs at the edges, the middle plain khaki",
'potion':T+INK+"an apothecary linen cloth, cream with khaki faint round ring stains and a few small slate herb sprigs and drops only at the extreme corners, the middle completely empty",
'die':T+INK+"a dice tray lined with khaki felt and a slate wood rim, tiny chips and scratched pips at the corners only, the middle completely empty",
'spell':T+INK+"a khaki page with faint slate ruled lines and tiny star marks and ink blots at the edges, the middle empty",
'purse':T+INK+"a rough khaki burlap sack cloth with coarse slate stitched edges and a faint round coin stain in one corner, the middle plain"}
UP=T+INK+"an old sheet of parchment paper, cream with slate edge stains, with a very large bold upward pointing chevron arrow shaped like a caret ^ drawn as a thick khaki band filling the middle of the picture from the lower left corner up to a point in the centre top and down to the lower right corner, clearly visible"
jf='art/pixellab-cardbg/jobs2.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[1:]:
    k,_,sd=arg.partition(':');seed=int(sd) if sd else 17
    if k=='upgrade':
        init=Image.open('art/pixellab-cardbg/raw/ink_skill_0.png').convert('RGBA')
        r=A.call('create_image_pixflux',{"description":UP,"width":96,"height":64,"no_background":False,"init_image_base64":b64(init),"init_image_strength":int(os.environ.get('STR','160')),"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":seed})
        J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True);continue
    r=A.call('create_image_pixflux',{"description":P[k],"width":96,"height":64,"no_background":False,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":seed})
    J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
