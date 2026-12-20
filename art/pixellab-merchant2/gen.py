"""Mysterious caped merchant + his banner, concept. python3 art/pixellab-merchant2/gen.py keeper|banner [seed] [strength]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
k=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 7;st=int(sys.argv[3]) if len(sys.argv)>3 else 90
if k=='keeper':
    init=Image.open('art/handoff/merchant-hooded/doll/merchant_hooded_east.png').convert('RGBA')
    r=A.call('create_image_pixflux',{"description":"a mysterious travelling merchant seen from the side facing right, a long black cape to the ground with a high collar and a deep hood, the whole face is a pure black void under the hood with no skin and no eyes visible, only darkness, a heavy backpack under the cape, tattered dark hem with a few faint neon green stitched lines, chibi dark fantasy pixel art, one pixel dark outline, transparent background","width":48,"height":48,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
else:
    r=A.call('create_image_pixflux',{"description":"a very old tattered banner hanging from a pole, black cloth with torn ragged edges and long folds, a stitched neon green emblem and glowing neon green stitched lines, mainly black and neon green, pixel art, straight on, transparent background, no text","width":64,"height":96,"no_background":True,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-merchant2/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
