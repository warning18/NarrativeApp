"""Hero doll bases (pro mode, style_character_id = Starter_basic_hero, hero palette, 48 px, side view): 10 gens each. python3 art/pixellab-hero-doll/base.py elf|voidkin"""
import sys,json
sys.path.insert(0,'art/pixellab-backgrounds');sys.path.insert(0,'art/pixellab-icons-v2');import batchA_gen as A
from palette import PAL
HERO='de5e44f4-1c9d-4043-96cf-eed8d324a086'
D={
'elf':"a bare elf adventurer, slender, long pointed ears, light skin, long hair tied back, a plain green-brown tunic and trousers and boots, no weapon, no armour, chibi",
'voidkin':"a bare voidkin adventurer, pale grey-violet skin, faint glowing violet eyes, small dark curved horns, a plain dark-grey tunic and trousers and boots, no weapon, no armour, chibi",
}
k=sys.argv[1];jf='art/pixellab-hero-doll/jobs.json'
try: jobs=json.load(open(jf))
except Exception: jobs={}
r=A.call('create_character',{"description":D[k],"name":k+"_base","mode":"pro","style_character_id":HERO,"size":48,"view":"side","palette":['#%02X%02X%02X'%c for c in PAL]})
print(k,r[:300].replace('\n',' | '),flush=True);jobs.setdefault(k+'_base',[]).append(r);json.dump(jobs,open(jf,'w'))
