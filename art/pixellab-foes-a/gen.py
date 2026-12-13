"""Tier A foe stills: create_character standard/oblique (1 gen, 4 directions), the west view is the sprite. python3 art/pixellab-foes-a/gen.py <foe> [size]"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
P={
'catacomb_ghoul':"a hunched emaciated ghoul, grey-green sunken skin, long thin arms with clawed hands, ragged brown pilgrim rags and a torn hood, bare hungry face with dark eye sockets, dark fantasy",
'bone_sexton':"an undead sexton, a tall gaunt skeleton-faced man in a dusty black cassock with a bone-white skull face, holding a long wooden spade, a ring of keys at his belt, dark fantasy",
'drowned_pilgrim':"a drowned pilgrim, sodden dark blue-grey robes dripping with black water, seaweed in the hood, pale waterlogged skin, a rope-bound wooden staff, dark fantasy",
'hollow_reflection':"a hollow mirror-double of an adventurer, a dark glassy grey silhouette figure with pale cracked glass-like skin, an empty blank face, a plain grey tunic and cloak, faint shimmering edges, dark fantasy"}
k=sys.argv[1];size=int(sys.argv[2]) if len(sys.argv)>2 else 48
r=A.call('create_character',{"description":P[k],"name":k,"mode":"standard","view":"oblique","n_directions":4,"size":size,"proportions":{"type":"preset","name":"chibi"},"outline":"single color black outline","shading":"medium shading","detail":"medium detail"})
jf='art/pixellab-foes-a/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'character_id') or A.field(r,'id'));json.dump(J,open(jf,'w'));print(k,r[:300])
