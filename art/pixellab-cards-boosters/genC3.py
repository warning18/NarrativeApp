"""Slot-true card from a skeleton, 1 gen: python3 genC3.py <leather|plate> <seed> <strength>"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
D={'leather':"a card bound in brown leather with stitched edges and riveted iron corner plates, a plain empty leather picture window, a dark empty name band, a plain empty parchment panel below",
'plate':"a stamped dark iron plate card with rivets on a coarse cloth backing, a plain empty leather picture window, a dark empty name band, a plain empty leather panel below"}
BASE="16-bit pixel art of ONE blank medieval trading card seen straight from the front, filling the whole image, portrait, worn, sober, matte, not shiny, no text, no letters, no symbol, flat empty plain windows, "
src=f'art/pixellab-cards-boosters/skelC/{k}.png'
im=base64.b64encode(open(src,'rb').read()).decode()
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"init_image_base64":im,"init_image_strength":st,"description":BASE+D[k],"width":104,"height":172,"no_background":False,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault('S_'+k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=104,h=172,strength=st));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
