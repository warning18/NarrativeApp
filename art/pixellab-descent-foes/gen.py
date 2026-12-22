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
S2="grim dark fantasy chibi pixel art, thick dark outline, "
D['thorn_liana3']=S2+"a hunched living plant monster of thick twisting pale lime green and yellow-green thorny vines with bright golden-yellow thorn tips, shaped like a thin humanoid, long grasping vine arms, a round head made of tight overlapping leaves with a big warm orange flower bud on top, no face, no skull, a bright light rim along its edges, chibi"
D['moss_warden']=S2+"a hooded ancient stone warden, a tall cracked grey stone statue come alive in ruined armour thickly covered in bright green moss, a heavy stone hammer, two glowing pale blue-white eyes in the dark hood, a few amber cracks, chibi"
D['bone_keeper']=S2+"a tall gaunt skeletal keeper made of huge pale yellow-white Titan bones, a bone crown and a ribcage with a small amber lantern inside, long bone fingers holding a ledger and a long bone staff, dark rags, chibi"
D['lantern_husk']=S2+"a burnt-out hollow husk of an old lamp-bearer, a thin humanoid of dark grey ash and cracked clay in a tattered grey robe, a big old brass lantern for a head burning with a steady amber flame, glowing amber cracks, chibi"
D['relic_hunters']=S2+"an Inquisition relic hunter in a white-grey tabard over dark armour with a red cross, a hood, a heavy sack of stolen relics on his back, a crowbar and a short sword, grim, chibi"
D['strangler_fig']=S2+"a strangler fig tree creature, a thick twisted trunk of braided grey-brown roots shaped like a huge humanoid, root arms ending in gripping fingers, leafy green crown, a dark hollow face in the trunk with two small amber eyes, chibi"
jf='art/pixellab-descent-foes/jobs.json'
try: jobs=json.load(open(jf))
except Exception: jobs={}
for k in sys.argv[1].split(','):
    r=A.call('create_character',{"description":D[k],"name":k,"size":48,"view":"low top-down","proportions":{"type":"preset","name":"chibi"}})
    print(k,r[:300].replace('\n',' | '),flush=True);jobs.setdefault(k,[]).append(r)
    json.dump(jobs,open(jf,'w'))
