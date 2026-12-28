"""Whole-card drafts, 1 gen per call: python3 genC.py <idea> <seed> [w h]  (ideas in D)"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed=sys.argv[1],int(sys.argv[2]); w=int(sys.argv[3]) if len(sys.argv)>3 else 104; h=int(sys.argv[4]) if len(sys.argv)>4 else 172
BASE="16-bit pixel art of ONE blank medieval trading card seen straight from the front, filling the whole image, portrait, a large EMPTY FLAT dark plain rectangular window in the upper two thirds (no picture, no figure, no symbol, no letters), and a plain flat empty panel in the lower third, worn, sober, matte, not shiny, no text, "
D={'leather':"a card bound in brown leather with stitched edges and riveted iron corner plates, dark iron border, scuffed",
'parchment':"an illuminated parchment page set in a carved dark wood frame with small iron nails at the corners, worn cream parchment panel",
'plate':"a stamped dark iron metal plate with rivets, mounted on a coarse cloth backing, worn edges, a plain engraved border"}
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":BASE+D[k],"width":w,"height":h,"no_background":False,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json'
try: J=json.load(open(jf))
except Exception: J={}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=w,h=h));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
