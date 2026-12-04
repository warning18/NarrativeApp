"""Dress a people's base in a calling: create_image_pixflux img2img from the base's east frame, 48x48, hero palette forced, 1 gen per try.
python3 art/pixellab-hero-doll/dress.py <people> [callings] [seed] [strength]"""
import sys,json,io,base64,os,glob
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
CALL={
'warrior':"wearing grey steel shoulder plates and a chest plate over a brown leather belt and boots, a short sword at the hip, armoured fighter",
'mage':"wearing a long black robe with orange trim, wide sleeves, holding a small staff, a mage",
'rogue':"wearing a brown hooded leather jerkin and dark trousers, a dagger at the belt, the hood up, a rogue",
'cleric':"wearing white and gold plate armour with a blue tabard and a small holy symbol, a cleric",
'ranger':"wearing a brown hooded cloak and green tunic, a long bow and a quiver on the back, a ranger",
}
BASE={'elf':'art/pixellab-hero-doll/raw/elf_zip/Idle/rotations/east.png'}
PEOPLE={'elf':"an elf with long pointed ears and long hair tied back, ",'dwarf':"a stocky dwarf with a thick beard, ",'orc':"a green-skinned orc with small tusks, ",'voidkin':"a pale grey-violet voidkin with glowing violet eyes and small dark horns, "}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
people=sys.argv[1];only=[x for x in (sys.argv[2] if len(sys.argv)>2 else '').split(',') if x] or list(CALL)
seed=int(sys.argv[3]) if len(sys.argv)>3 else 161;st=int(sys.argv[4]) if len(sys.argv)>4 else 130
base=Image.open(BASE[people]).convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
jf='art/pixellab-hero-doll/jobs_dress.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
for c in only:
    d="pixel art chibi hero, side view facing east, "+PEOPLE[people]+CALL[c]+", same body and face as the init image, clean dark outline, no background"
    r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"side","direction":"east","init_image_base64":b64(base),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
    jobs.setdefault(f'{people}_{c}',[]).append(A.field(r,'job_id'));print(people,c,jobs[f'{people}_{c}'][-1],flush=True);json.dump(jobs,open(jf,'w'))
