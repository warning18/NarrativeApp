"""Textured packet base: pixflux image-to-image from the code base, Apollo forced, 56x100, 1 gen a try. python3 gen.py <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
init=Image.open('art/pixellab-packets/base_code.png').convert('RGBA')
D="pixel art medieval item, a thick plump packet of worn parchment folded like a letter around a stack of cards, seen from the front, a triangular flap on top, rough uneven darker edges, deep fold creases with shadow, old stains and wear, edges of cards sticking out at the top under the flap, light from the top left, flat colours, 1 pixel dark outline, no seal, no ribbon, no text, no shine, no dithering"
seed,st=int(sys.argv[1]),int(sys.argv[2])
r=A.call('create_image_pixflux',{"description":D,"width":init.width,"height":init.height,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-packets/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else []
J.append(dict(seed=seed,st=st,job=A.field(r,'job_id')));json.dump(J,open(jf,'w'));print(seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
