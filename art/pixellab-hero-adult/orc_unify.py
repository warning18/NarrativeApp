"""Orc warrior south: unify the composite (original head, short hair, bulkier try-0 body) with a low-strength img2img. 1 gen. python3 art/pixellab-hero-adult/orc_unify.py <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
seed,st=int(sys.argv[1]),int(sys.argv[2])
src=Image.open('art/pixellab-hero-adult/orc_short_init.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
d="pixel art chibi hero, front view, green-skinned orc warrior with small tusks, short cropped dark hair close to the head, broad bulky body in red and white armour, same face, same armour, same palette and size as the init image, clean dark outline, no background"
r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"low top-down","init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
jf='art/pixellab-hero-adult/jobs_orc.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault('unify',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(seed,st,J['unify'][-1])
