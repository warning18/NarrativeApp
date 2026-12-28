"""Packet B polish/generation, 1 gen per call. python3 genB.py <tag> <seed> [init_png] [strength]"""
import sys,json,os,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
tag,seed=sys.argv[1],int(sys.argv[2]); init=sys.argv[3] if len(sys.argv)>3 else None; st=int(sys.argv[4]) if len(sys.argv)>4 else 120
D="16-bit pixel art game item, a medieval card booster pack seen from the front: a brown leather pouch with a gathered crimped pleated top tied with twine and a knot, stitched edges, worn scuffs, one big dark stamped anvil emblem pressed into the middle, sober, not shiny, no text, transparent background, standing upright"
kw={}
if init: kw={"init_image_base64":base64.b64encode(open(init,'rb').read()).decode(),"init_image_strength":st}
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{**kw,"description":D,"width":48,"height":96,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(tag,[]).append(dict(job=A.field(r,'job_id'),seed=seed,init=init,strength=st if init else None));json.dump(J,open(jf,'w'));print(tag,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
