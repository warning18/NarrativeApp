"""Venom slash still: pixflux 96x96, init = code composite, Apollo forced, 1 gen a try. python3 art/pixellab-venom/gen.py seed:strength ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
init=Image.open('art/pixellab-venom/init.png').convert('RGBA');pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
D="pixel art skill effect, one single diagonal blade slash seen from the side, a dark near-black purple blade shape whose edge is bright green with a hot yellow-green highlight, thick drops of green venom dripping from it, dark and menacing, nothing else, no character, no background"
jf='art/pixellab-venom/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else []
for a in sys.argv[1:]:
    s,st=[int(x) for x in a.split(':')]
    r=A.call('create_image_pixflux',{"description":D,"width":96,"height":96,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":s})
    J.append({'kind':'still','seed':s,'st':st,'job':A.field(r,'job_id')});json.dump(J,open(jf,'w'));print(a,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
