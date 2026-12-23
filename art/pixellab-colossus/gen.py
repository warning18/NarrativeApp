"""Colossus fight plates, 180x320, create_image_pixen, 1 gen each. python3 art/pixellab-colossus/gen.py <tower|descent> <seed>"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
S="16-bit pixel art, dark ink outline, flat colour clusters, few tones per material, no smooth gradient, no fine noise, portrait scene, the lowest quarter of the picture is calm, dark and empty, no text, no characters, no UI"
D={'tower':"a colossal armoured sovereign in black and violet plate with gold trim and a tall spiked crown, seen from low, filling the whole picture: head and shoulders at the very top, the face looking down with two small glowing violet eyes, one enormous gauntleted arm coming down across the picture with the huge fist planted on the ground, the body below breaking apart into waves of grey ash and dust, open dark void sky with faint stars behind, "+S,
'descent':"a colossal ancient stone giant of grey-green moss-covered stone with gold light in the cracks, leaning over the viewer, a calm stone face high at the top with a crown of tangled roots, one enormous open stone hand reaching toward the viewer in the foreground, roots and moss on the stone, mist and small tiny ruins far below, pale green mist sky, "+S}
k,seed=sys.argv[1],int(sys.argv[2])
r=A.call('create_image_pixen',{"description":D[k],"width":180,"height":320,"no_background":False,"view":"side","outline":"single color black outline","detail":"medium detail","seed":seed})
jf='art/pixellab-colossus/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l or 'job' in l])
