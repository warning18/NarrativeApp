"""Rare merchants touch-ups. python3 art/pixellab-rare/gen2.py <scribe|reli|knotbanner> [seed] [strength]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
k=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 7;st=int(sys.argv[3]) if len(sys.argv)>3 else 90
S="chibi dark fantasy pixel art, seen from the side facing right, one pixel dark outline, transparent background, "
R='art/pixellab-rare/raw/'
if k=='scribe':
    init=Image.open(R+'keeper_scribe_2.png').convert('RGBA')
    r=A.call('create_image_pixflux',{"description":S+"a thin tall figure in an ash grey long robe and hood, the face a pure black void under the hood, the two long wide sleeves are BRIGHT VERMILION RED cloth clearly red, red arms and red hands, a vermilion quill in one hand","width":64,"height":64,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
elif k=='reli':
    init=Image.open(R+'keeper_pawn_0.png').convert('RGBA')
    r=A.call('create_image_pixflux',{"description":S+"a very tall thin figure standing perfectly straight like a candle, a near-black cloak falling to the ground in long straight folds, a high stiff collar like a halo in old gold, old gold trim on the hem, the face a pure black void in shadow, completely still","width":64,"height":64,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
else:
    r=A.call('create_image_pixflux',{"description":"a tattered banner hanging from a pole, dark madder rust red cloth with torn ragged edges and long folds, a bold cream six-sided die with pips bound by a loop of thread tied in a big knot as the emblem, thread stitched edge lines, pixel art, straight on, transparent background, no text","width":64,"height":96,"no_background":True,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-rare/jobs2.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
