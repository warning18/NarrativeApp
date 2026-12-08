"""Dress the DWARF MAGE south as a rogue: img2img, hero palette, 48 px, 1 gen. python3 art/pixellab-hero-adult/dwarf_dress.py <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
seed,st=int(sys.argv[1]),int(sys.argv[2])
src=Image.open('art/pixellab-hero-doll/turntable/dwarf_mage/south.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
d="pixel art chibi dwarf, front view, same face, dark brown beard, body and build as the init image, keep the dark beard and the dark hooded face of the init image, but dressed as a rogue: dark brown leather jerkin and trousers, a short steel dagger held in each hand, no staff, no robe, no grey beard, same art style, same palette and size, clean dark outline, no background"
r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"low top-down","init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
jf='art/pixellab-hero-adult/jobs_dwdress.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault('s',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(seed,st,J['s'][-1])
