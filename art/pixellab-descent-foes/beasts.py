"""Descent non-humanoid stills: pixflux 48x48, south view, 1 gen a try. python3 art/pixellab-descent-foes/beasts.py id:seed ..."""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
S="grim dark fantasy chibi pixel art game sprite, full body seen from the front at a low top-down angle, thick black outline, muted dark green and grey colours with one amber accent, "
D={
'jaguar':S+"a black jaguar prowling toward the viewer, very dark fur with faint rosette spots, glowing yellow-green eyes, a pale golden rim light on its back, chibi",
'caiman':S+"a big dark green caiman crocodile lying low seen from the front and above, open jaws with pale teeth, bumpy scaly back, a yellow eye, chibi",
'leafcutters':S+"a swarm of giant leafcutter ants marching together toward the viewer, each carrying a bright green leaf piece over its back, dark red-brown bodies, a small pile of them",
'leafcutters2':S+"four big glossy red-brown ants with six legs, antennae and big jaws, marching in a row toward the viewer, each one carrying a large flat bright green leaf piece held up in its jaws, clearly insects",
'finger2':S+"a giant grey stone hand of a buried colossus with only one huge index finger pointing straight up out of the ground, clearly a finger with a wide knuckle crease and a rounded stone fingernail at the tip, the other fingers buried, cracks, moss at the base, a thin amber glow in a crack",
'finger3':S+"one enormous pale grey stone human finger rising from the ground like a tower, bent slightly forward at the middle knuckle with skin-like wrinkles carved in the stone, a wide rounded fingernail at the tip, cracked, glowing amber cracks, the base buried in moss and roots, looks like a finger and not a rock",
'leafcutters3':S+"a single giant leafcutter ant seen from above and the front, shiny dark red-brown body with a segmented head, two antennae, six legs, big mandibles, a large bright green leaf piece held upright in its jaws like a sail",
'hand4':S+"a colossal grey stone hand of a buried giant reaching up out of the ground with four stout fingers curled and the long index finger raised and pointing up, clearly a hand, knuckles and fingernails carved in cracked stone, moss between the fingers, thin amber glowing cracks",
'jaguar2':S+"a golden-orange jaguar with bold black rosette spots prowling toward the viewer, a pale cream chest, glowing green eyes, bright warm rim light along its back, chibi",
'caiman2':S+"a big grey-brown olive caiman crocodile lying low seen from the front and above, a pale cream throat and open jaws with white teeth, bumpy back with pale ridges, a bright amber eye, a light rim along its back, chibi",
'jaguar3':S+"a huge heavy muscular adult golden jaguar with bold black rosette spots, thick neck and broad shoulders, body low to the ground in a prowling crouch with head lowered toward the viewer, filling the whole picture width, green eyes, bright warm rim light along its back, not a kitten, not cute, menacing",
'hand5':S+"a colossal grey stone hand of a buried giant reaching up out of the ground with the long index finger raised, big and tall filling the whole picture, clearly a hand with knuckles and fingernails, cracked light grey stone with a bright pale rim light on its edges and strong glowing amber light in every crack, moss at the base",
'hand6':S+"a colossal grey stone hand of a buried giant reaching up out of the ground with four stout fingers curled and the long index finger raised and pointing up, clearly a hand, knuckles and fingernails carved in cracked light grey stone, a pale light rim on the edges of the stone, moss between the fingers, bright amber glowing cracks across the knuckles",
'howler_pack':S+"three howler monkeys in a group, black fur and dark red-brown beards, the middle one howling with its mouth wide open, long tails, dark leaves in their fur",
'waking_finger':S+"a giant grey stone finger of a buried colossus rising out of the ground, a big knuckle and a stone fingernail, cracked, moss on the knuckle, a thin glowing amber crack, one tall rounded column shape",
}
SZ={'hand5':60,'hand6':60}
jf='art/pixellab-descent-foes/beast_jobs.json'
J=json.load(open(jf)) if os.path.exists(jf) else {}
for a in sys.argv[1:]:
    k,_,sd=a.partition(':');seed=int(sd or 41)
    r=A.call('create_image_pixflux',{"description":D[k],"width":SZ.get(k,48),"height":SZ.get(k,48),"no_background":True,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","view":"low top-down","direction":"south","seed":seed})
    J.setdefault(k,[]).append({'job':A.field(r,'job_id'),'seed':seed});json.dump(J,open(jf,'w'));print(a,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
