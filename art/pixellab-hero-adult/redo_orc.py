"""Real orc redraw: img2img from the ORIGINAL orc south (hero palette), bulkier build and short cropped hair. python3 art/pixellab-hero-adult/redo_orc.py <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
seed,st=int(sys.argv[1]),int(sys.argv[2])
src=Image.open('art/pixellab-hero-doll/turntable/orc_warrior/south.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
d="pixel art chibi hero, front view, the same green-skinned orc warrior with the same face and small tusks and the same red and white armour and belt, but bulkier: much broader shoulders and chest, thicker muscular arms and thick legs, a slightly wider stance, short cropped dark hair close to the head with no long hair at the sides, same art style, same palette and same size as the init image, clean dark outline, no background"
r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"low top-down","init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
jf='art/pixellab-hero-adult/jobs_orc.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault('south',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(seed,st,J['south'][-1])
