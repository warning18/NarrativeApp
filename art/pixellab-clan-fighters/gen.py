"""Six clan fighters (allies), v3 characters, 48 px, low top-down: 2 gens each, no seed on this tool. python3 art/pixellab-clan-fighters/gen.py id[,id]"""
import sys,json
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
S="grim dark fantasy pixel art RPG character, muted dark colours, thin dark outline, a young adult hero ally with a clearly visible friendly human face, upright confident stance, not a monster, not ragged, "
D={
'lantern_warden':S+"a Lantern Dominion warden in a deep blue tabard over steel chain mail with a white sash, an open steel helm, holding a tall spear in one hand and a lit blue-white hanging lantern on a hook at the belt, blue and steel colours",
'vigil_watcher':S+"a Grey Vigil watcher in a long plain grey cloak with the hood pushed back, short grey hair, a large gold-yellow eye badge on the chest, a long grey watch staff with a gold tip and a short sword at the hip, grey and gold colours",
'mire_courtier':S+"a Mire Courts courtier in an elegant long dark swamp-green coat with a high collar and pale leaf embroidery, a pale green leaf brooch, reed-green hair, gloves and a slender rapier, green colours, graceful and calm",
'salt_crow':S+"a Salt Crow smuggler in a long dark coat with a crimson-pink sash and black crow feathers on the shoulder mantle, no hat, tied-back hair, a rope coil with a small anchor at the belt and a short cutlass, black and crimson colours",
'cinder_blade':S+"a Cinder Compact blade, a lean swordsman in a dark leather jerkin with orange trim and a short orange scarf, a long straight sword in one hand with a faintly ember-orange edge, a leather apron and smith's gloves, orange and dark brown colours",
'ashen_penitent':S+"an Ashen Penitent in clean pale ash-grey robes tied with a violet cloth sash, no hood, short hair, hands wrapped in grey cloth, a small censer with a flame on a chain in one hand and a violet-trimmed cross on the chest, grey and violet colours, calm and kind",
}
jf='art/pixellab-clan-fighters/jobs.json'
try:jobs=json.load(open(jf))
except Exception:jobs={}
for k in sys.argv[1].split(','):
    r=A.call('create_character',{"description":D[k],"name":k,"size":48,"view":"low top-down","proportions":{"type":"preset","name":"default"}})
    print(k,r[:260].replace('\n',' | '),flush=True);jobs.setdefault(k,[]).append(r);json.dump(jobs,open(jf,'w'))
