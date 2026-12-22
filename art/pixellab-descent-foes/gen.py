"""Green Descent foe samples: v3 characters, 48 px, low top-down (2 gens each). python3 art/pixellab-descent-foes/gen.py id[,id] [suffix]"""
import sys,json
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
S="grim dark fantasy chibi pixel art, muted desaturated dark green and grey colours with one amber accent, thick dark outline, "
D={
'thorn_liana':S+"a hunched tangle of thick thorny green vines and roots shaped like a thin humanoid, long grasping vine arms, sharp thorns, a pale bud for a head, a few dark red thorn tips, chibi",
'thorn_liana2':S+"a hunched living plant monster made entirely of thick twisting green thorny vines and roots with dark green leaves, shaped like a thin humanoid, long grasping vine arms with sharp thorns, a head of tight green leaves and one closed pink-white flower bud, no skull, no bones, no face, chibi",
'stone_sentinel':S+"a heavy broad stone sentinel guardian in cracked grey stone armour with a blank helmet face, a huge stone shield and a short stone mace, moss and vines on it, a thin amber glow in the cracks, chibi",
'crow_expedition':S+"an expedition leader in a long dark coat and a black crow-beak mask with a wide hat, a coil of rope over the shoulder and a pack with a small lantern, dark feathers on the shoulders, chibi",
}
jf='art/pixellab-descent-foes/jobs.json'
try: jobs=json.load(open(jf))
except Exception: jobs={}
for k in sys.argv[1].split(','):
    r=A.call('create_character',{"description":D[k],"name":k,"size":48,"view":"low top-down","proportions":{"type":"preset","name":"chibi"}})
    print(k,r[:300].replace('\n',' | '),flush=True);jobs.setdefault(k,[]).append(r)
    json.dump(jobs,open(jf,'w'))
