"""Turntable figures: (1) dress the base's south frame (pixflux img2img, 1 gen), (2) create_character v3 from that south frame (+ the approved east frame as a direction_image), 1 gen -> 8 directions.
python3 art/pixellab-hero-doll/turn.py dress <people> <callings> [seed] [strength]
python3 art/pixellab-hero-doll/turn.py char <people> <callings>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');sys.path.insert(0,'art/pixellab-hero-doll');import batchA_gen as A
from PIL import Image
CALL={
'warrior':"wearing grey steel shoulder plates and a chest plate over a brown leather belt and boots, a short sword at the hip, armoured fighter",
'mage':"wearing a long jet black robe with orange trim at the sleeves and hem, black cloth, holding a small staff, a mage",
'rogue':"wearing a big brown leather hood pulled up covering the hair, a brown leather jerkin and dark trousers, a dagger at the belt, no green clothes, a rogue",
'cleric':"wearing white and gold plate armour with a blue tabard and a small holy symbol, a cleric",
'ranger':"wearing a brown hooded cloak over a green tunic, dark brown hair, a long bow and a quiver on the back, a ranger",
}
WEAP={
'warrior':"wearing grey steel shoulder plates and a chest plate over a brown leather belt, holding a big battle axe in one hand, armoured fighter",
'mage':"wearing a long black robe with orange trim, holding a long wooden staff with a glowing orange tip in one hand, a mage",
'rogue':"wearing a brown hood pulled up and a brown leather jerkin, holding a long steel dagger in one hand, a rogue",
'cleric':"wearing white and gold plate armour with white shoulders and a blue tabard, the same outfit, with a thick grey iron mace with a big spiked ball head held in the right hand at the side, the mace clearly visible, a cleric",
'ranger':"wearing a brown hooded cloak over a green tunic, holding a long wooden bow in one hand and a quiver on the back, a ranger",
}
PEOPLE={'elf':"an elf with long pointed ears and long hair tied back, ",'dwarf':"a stocky dwarf with a thick beard, ",'orc':"a broad stocky green-skinned orc with a heavy jaw and two small tusks, thick neck, ",'voidkin':"a pale voidkin with two black curved horns, glowing violet eyes and long black hair, "}
BASE={'elf':'art/pixellab-hero-doll/raw/elf_zip/Idle/rotations/','dwarf':'art/pixellab-npc-export/01_hero_no_armor_and_no_shie/native48/','orc':'art/pixellab-npc-export/04_hero_orc_starter/native48/','voidkin':'art/pixellab-hero-doll/raw/voidkin_base/'}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
mode,people=sys.argv[1],sys.argv[2];cs=[x for x in sys.argv[3].split(',') if x]
jf='art/pixellab-hero-doll/jobs_turn.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
if mode=='dress':
    seed=int(sys.argv[4]) if len(sys.argv)>4 else 171;st=int(sys.argv[5]) if len(sys.argv)>5 else 130
    base=Image.open(BASE[people]+'south.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
    for c in cs:
        d="pixel art chibi hero, front view facing the viewer, "+PEOPLE[people]+(WEAP if os.environ.get('WEAPONS')=='1' else CALL)[c]+", same body and face as the init image, clean dark outline, no background"
        r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"side","direction":"south","init_image_base64":b64(base),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(f'{people}_{c}_south',[]).append(A.field(r,'job_id'));print('dress',people,c,jobs[f'{people}_{c}_south'][-1],flush=True);json.dump(jobs,open(jf,'w'))
else:
    for c in cs:
        south=Image.open(f'art/pixellab-hero-doll/raw/turn/{people}_{c}_south/get_image_0.png').convert('RGBA')
        args={"description":f"{people} {c}, chibi","name":f"{people}_{c}_turn","mode":"v3","reference_image_base64":b64(south),"view":"side","proportions":{"type":"preset","name":"chibi"}}
        ep=f'art/pixellab-hero-doll/wave1/{people}_{c}_idle_east.png'
        if os.path.exists(ep) and os.environ.get('NOEAST')!='1':args["direction_images"]={"east":b64(Image.open(ep).convert('RGBA'))}
        r=A.call('create_character',args);print('char',people,c,r[:260].replace('\n',' | '),flush=True)
        jobs.setdefault(f'{people}_{c}_char',[]).append(r);json.dump(jobs,open(jf,'w'))
