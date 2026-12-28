"""Packet B materials, 1 gen per call: python3 genB2.py <supplies|purse|crows|gearopen> <seed> <strength> [height]"""
import sys,json,os,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); h=int(sys.argv[4]) if len(sys.argv)>4 else 96
BASE="16-bit pixel art game item, a medieval card booster pack seen from the front, standing upright: a gathered crimped pleated top bound with a cord and a knot, stitched edges, worn, sober, not shiny, one round pressed blank disc in the middle with NO symbol on it, transparent background, "
D={'supplies':"made of pale cream linen canvas with a visible weave, patched, a green cord, green stitching",
'purse':"made of dark red velvet-like cloth, a gold cord and gold stitched edges, a small gold tassel",
'gamble':"made of very dark plum-black cloth with thick RED stitching and a red cord, a wide dark belt band with a red buckle, mysterious and ominous",
'crows':"made of dark charcoal cloth with a faint purple tint and iron-grey straps, a silver cord, a wide iron-grey belt band across the top third"}
src='art/pixellab-cards-boosters/raw/gearB_0_s1.png'
im=base64.b64encode(open(src,'rb').read()).decode()
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"init_image_base64":im,"init_image_strength":st,"description":BASE+D[k],"width":48,"height":96,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobs.json';J=json.load(open(jf))
J.setdefault('B_'+k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,init=src,strength=st));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
