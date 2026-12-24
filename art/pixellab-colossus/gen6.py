"""Img2img on the clean T1/T2 plates to get real cloth. python3 gen6.py <T1|T2> <seed> <strength>"""
import sys,json,os,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
f={'T1':'T1_floors1-9','T2':'T2_floors11-14'}[k]
P={'T1':"16-bit pixel art background plate, dark ink outline, same stone street and arched dark door, two long red cloth war banners hanging from the wall on both sides of the great door with soft folds, a bright cloth highlight and a dark fold shadow, gold fringe at the hem, warm orange lantern light on the stones and the cloth, wet cobbles, darker top third",
'T2':"16-bit pixel art background plate, dark ink outline, same stone hall with columns, a long worn red carpet runner down the middle of the floor with dark red border stripes, frayed edges and pale scuffs, following the floor perspective, stone tile showing at both sides, tall red cloth drapes hanging between the columns with deep folds and gold hem, candlelight, darker top third"}
b=base64.b64encode(open(f'art/pixellab-colossus/clean/{f}.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":P[k],"width":180,"height":320,"no_background":False,"init_image_base64":b,"init_image_strength":st,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-colossus/jobs6.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,strength=st));json.dump(J,open(jf,'w'));print(k,seed,st,r[:600])
