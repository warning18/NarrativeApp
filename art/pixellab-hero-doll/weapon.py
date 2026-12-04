"""Add a weapon to an accepted dressed south frame (pixflux img2img, high strength to keep the outfit), 1 gen per try. python3 art/pixellab-hero-doll/weapon.py <callings> [seed] [strength]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
W={'warrior':"holding a long steel sword in the right hand, the sword blade pointing down at the side and clearly visible",
'mage':"holding a long wooden staff with a glowing orange tip upright in the right hand, the staff clearly visible",
'rogue':"holding a long steel dagger in the right hand pointing down at the side, the dagger blade clearly visible",
'cleric':"holding a long-handled iron war mace with a big round spiked metal head, raised beside the body in the right hand, the mace taller than the shoulder and clearly visible"}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
cs=[x for x in sys.argv[1].split(',') if x];seed=int(sys.argv[2]) if len(sys.argv)>2 else 221;st=int(sys.argv[3]) if len(sys.argv)>3 else 190
pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
jf='art/pixellab-hero-doll/jobs_weapon.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
for c in cs:
    base=Image.open(f'art/pixellab-hero-doll/raw/elfw/{c}_prev_south.png').convert('RGBA')
    d="pixel art chibi elf hero, front view facing the viewer, the same elf character, same outfit, same face and hair, "+W[c]+", clean dark outline, no background"
    r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"side","direction":"south","init_image_base64":b64(base),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
    jobs.setdefault(c,[]).append(A.field(r,'job_id'));print('weapon',c,jobs[c][-1],flush=True);json.dump(jobs,open(jf,'w'))
