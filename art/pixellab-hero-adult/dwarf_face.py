"""Dwarf rogue v2: re-face a view like the original (dark masked face under a deep hood). img2img, hero palette, 48 px, 1 gen. python3 art/pixellab-hero-adult/dwarf_face.py <direction> <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
d,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
src=Image.open(f'art/pixellab-hero-adult/dwarf_rogue_v2/{d}.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
desc="pixel art chibi dwarf rogue, same body, dark hood, bandolier and steel dagger as the init image, but the face is mostly hidden: a dark cloth mask over the nose and mouth with a dark grey beard, deep hood shadow over the forehead, only one small eye visible, no bare skin on the face"
r=A.call('create_image_pixflux',{"description":desc,"width":48,"height":48,"no_background":True,"view":"low top-down","init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
jf='art/pixellab-hero-adult/jobs_dwface.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(d,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(d,J[d][-1])
