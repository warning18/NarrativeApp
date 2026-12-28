"""Tiers from an accepted base, 1 gen per call: python3 genC2.py <idea> <tier> <seed> <strength>"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,t,seed,st=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
D={'leather':"a card bound in brown leather with stitched edges and riveted corner plates, dark iron border, scuffed",
'plate':"a stamped dark iron metal plate with rivets, mounted on a coarse cloth backing, worn edges, a plain engraved border"}
T={'common':"very plain: no corner plates, a thin plain border, simple and humble, grey iron only",
'rare':"better made: silver-grey steel corner plates and a row of silver rivets along the border, a small silver emblem on the lower panel edge",
'legendary':"richly made: gold-coloured corner plates and gold rivets, a gold crown with points standing on the top edge of the card, gold edging all round"}
BASE="16-bit pixel art of ONE blank medieval trading card seen straight from the front, filling the whole image, portrait, a large EMPTY FLAT dark plain rectangular window in the upper two thirds (no picture, no figure, no symbol, no letters), and a plain flat empty panel in the lower third, worn, sober, matte, not shiny, no text, "
src=f'art/pixellab-cards-boosters/rawC/{k}_0_s1.png'
im=base64.b64encode(open(src,'rb').read()).decode()
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"init_image_base64":im,"init_image_strength":st,"description":BASE+D[k]+", "+T[t],"width":104,"height":172,"no_background":False,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault(k+'_'+t,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=104,h=172,strength=st));json.dump(J,open(jf,'w'));print(k,t,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
