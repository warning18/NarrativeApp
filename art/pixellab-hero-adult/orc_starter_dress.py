"""Orc warrior from orc_starter: img2img from the orc_starter south (native48), hero palette, 48 px, 1 gen. python3 art/pixellab-hero-adult/orc_starter_dress.py <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
seed,st=int(sys.argv[1]),int(sys.argv[2])
src=Image.open('art/pixellab-npc-export/04_hero_orc_starter/native48/south.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
d="pixel art chibi hero, front view, the same dark green-skinned orc with the same face, tusks, short dark hair and stocky broad build as the init image, now dressed as a warrior: red and white plate shoulder pauldrons, red and white chest armour, a leather belt with a white loincloth, red armoured boots and bracers, same art style, same palette and size, clean dark outline, no background"
r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"low top-down","init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
jf='art/pixellab-hero-adult/jobs_orcst.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault('s',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(seed,st,J['s'][-1])
