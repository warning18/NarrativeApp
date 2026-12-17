"""Drawer elements: spark orb + 3 starter icons (pixflux 32x32, Apollo, 1 gen each), ice crust (pixen 24x24). python3 art/pixellab-drawer/gen.py <key> [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
T="a single bold chunky pixel art game icon glyph, one simple thick solid shape, centred, filling the picture, very simple silhouette that reads at tiny size, bright cream white with one accent colour, flat, transparent background, no text, "
P={'spark_orb':T+"a small round dark ink orb with one bright jagged cream and pale blue lightning bolt inside it",
'brimming_hand':T+"an open cupped hand holding a brimming drop of dark ink, thick solid hand silhouette",
'open_vein':T+"a single open palm-up hand seen from the front with a bright red vertical cut line across the palm and a red drop dripping from the fingertips, thick solid shapes",
'two_hands':T+"two open hands side by side, one left hand and one right hand, palms up, both clearly visible, thick solid pale shapes"}
k=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 17
if k=='ice_crust':
    r=A.call('create_image_pixen',{"description":"a square frame of jagged pale blue ice crystals and frost running around the border of the picture with a clear transparent empty middle, pixel art","width":24,"height":24,"no_background":True,"outline":"single color black outline","detail":"medium detail","seed":seed})
else:
    r=A.call('create_image_pixflux',{"description":P[k],"width":32,"height":32,"no_background":True,"color_image_base64":b64(pal),"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
jf='art/pixellab-drawer/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
