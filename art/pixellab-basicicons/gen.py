"""N3b: new skill icons for the basic attack (basic_strike) and the shield (basic_guard): pixen 16x16, 1 gen each. python3 art/pixellab-basicicons/gen.py <key> <seed>"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
D={'strike':"pixel art game icon: a plain steel sword pointing up-right, bright cream blade with a pale grey edge and a brown crossguard and grip, flat shading, clean, centred",
'guard':"pixel art game icon: a plain round wooden shield seen from the front with a grey steel rim and a small steel boss in the centre, flat shading, clean, centred"}
k,seed=sys.argv[1],int(sys.argv[2])
r=A.call('create_image_pixen',{"description":D[k],"width":16,"height":16,"no_background":True,"outline":"single color black outline","detail":"medium detail","seed":seed})
jf='art/pixellab-basicicons/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l][:1])
