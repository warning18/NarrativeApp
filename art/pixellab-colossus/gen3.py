"""Tower colossus, sand versions A-D, 180x320 create_image_pixen, 1 gen each. python3 gen3.py <A|B|C|D> <seed>"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
S="16-bit pixel art, clean dark ink outline, flat colour clusters, few tones per material, no smooth gradient, no fine noise, portrait scene, rounded eroded shapes, no spikes, no spires, no crown of points, no armour, no jewels, warm grey to dusty rust sand tones, dark night sky with a faint violet hint, one cold pale light, the lowest quarter of the picture is calm, dark and empty, no text, no characters, no UI"
D={'A':"a colossal giant rising out of a desert of ash-sand, bent far over the viewer, seen from low, one huge arm made of rolling waves of sand crashing down toward the viewer, the face only half formed out of sand, grains of sand pouring from the eyes and mouth, two pale cold lights for eyes, "+S,
'B':"an enormous buried face and two huge hands coming up out of the sand dunes, seen from low, the mouth opening wide like a sinkhole with sand running into it, two pale cold lights for eyes, the rest of the body still buried in the dunes, "+S,
'C':"a towering hollow giant made of sand wrapped round dark emptiness, no face, only a deep black hood-like hollow with two far pale lights deep inside, very long arms, the fingers dissolving into falling sand, seen from low, "+S,
'D':"an old worn stone giant statue being swallowed by its own sand, half of the face eaten away showing a dark void inside, one lit pale eye, the huge worn stone hand half sunk into sand, seen from low, "+S}
k,seed=sys.argv[1],int(sys.argv[2])
r=A.call('create_image_pixen',{"description":D[k],"width":180,"height":320,"no_background":False,"view":"side","outline":"single color black outline","detail":"medium detail","seed":seed})
jf='art/pixellab-colossus/jobs3.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l or 'job' in l])
