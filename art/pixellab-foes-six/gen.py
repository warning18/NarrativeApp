"""Six Tower foes (5 humanoid v3 characters, 48 px, low top-down, 2 gens each; the void hound needs another route) and the Ashen Penitent redo. python3 art/pixellab-foes-six/gen.py id[,id]"""
import sys,json
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
S="grim dark fantasy pixel art RPG monster, hostile and menacing at a glance, muted dark colours, thin dark outline, "
D={
'bone_sexton':S+"an undead sexton, a tall gaunt skeleton-faced man in a long dusty black cassock with a bone-white skull face and empty eye sockets, holding a long wooden spade upright in both hands, a ring of rusty keys at his belt, black and bone white",
'catacomb_ghoul':S+"a hunched emaciated ghoul bent far forward, grey-green sunken skin, very long thin arms hanging down to its knees with clawed hands, ragged brown pilgrim rags and a torn hood, a hungry open mouth and dark eye sockets, grey-green and brown",
'drowned_pilgrim':S+"a drowned pilgrim in sodden dark blue-grey robes dripping with black water, seaweed hanging from the hood and a long beard, pale bloated waterlogged skin, one hand held out to lead you, a rope-bound wooden staff in the other, blue-grey and weed green",
'hollow_reflection':S+"a hollow mirror-double of an adventurer, a pale silvery-grey glassy figure with cracked glass-like skin and a smooth blank empty face, a plain grey tunic and cloak, a drawn short sword, faint shimmering cracks along its edges, silver and pale grey",
'unmade_knight':S+"an unmade knight, an empty suit of dark steel plate armour with gaps between the plates and nothing inside, the open visor black and empty, tattered dark violet cape, a long two-handed sword held low, faint violet void light in the gaps, dark steel and violet",
'ashen_penitent2':"grim dark fantasy pixel art RPG character, muted dark colours, thin dark outline, an Ashen Penitent with a bare shaved head smeared with grey ash and a grey ash mark on the forehead, no hood, calm severe face, a deep violet robe with a violet sash and violet cross on the chest, hands wrapped in grey cloth, a small censer with a flame on a chain in one hand, violet clearly the dominant colour with only grey ash on the head and hands",
}
jf='art/pixellab-foes-six/jobs.json'
try:jobs=json.load(open(jf))
except Exception:jobs={}
for k in sys.argv[1].split(','):
    r=A.call('create_character',{"description":D[k],"name":k,"size":48,"view":"low top-down","proportions":{"type":"preset","name":"default"}})
    print(k,r[:200].replace('\n',' | '),flush=True);jobs.setdefault(k,[]).append(r);json.dump(jobs,open(jf,'w'))
