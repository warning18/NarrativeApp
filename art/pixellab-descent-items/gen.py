"""Descent +2 helm and boots, 32x32 create_image_pixflux, Apollo forced, 1 gen per call. python3 gen.py <helm|boots> <seed> [init_id] [strength]"""
import sys,json,os,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed=sys.argv[1],int(sys.argv[2]); init=sys.argv[3] if len(sys.argv)>3 else None; st=int(sys.argv[4]) if len(sys.argv)>4 else 80
BASE="16-bit pixel art game item icon, 32x32, chunky, thick dark outline, three-quarter view, centred, sober worn armour, muted grey iron and brown leather, light from the top left, transparent background, no text, no glow, "
D={'helm':"a dented iron miner's helmet: a rounded iron dome with a reinforced brow band, short cheek guards, two rivets, a leather chin strap and a few dents and scratches, better made than a plain cap",
'boots':"a sturdy pair of dark brown leather boots, one boot seen three-quarter, a plain iron toe cap, one strap with a buckle, soles worn flat, simple clean shapes, better made than plain boots"}
kw={}
if init: kw={"init_image_base64":base64.b64encode(open(f'/tmp/it/assets/icons/items/{init}.png','rb').read()).decode(),"init_image_strength":st}
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{**kw,"description":BASE+D[k],"width":32,"height":32,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-descent-items/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,init=init,strength=st if init else None));json.dump(J,open(jf,'w'));print(k,seed,init,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
