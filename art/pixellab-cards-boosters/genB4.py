"""Hand-painted open packs, 1 gen per call: python3 genB4.py <supplies|purse|gamble> <seed> <strength>"""
import sys,json,base64,io
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
D={'supplies':"pale cream linen canvas with a green cord and green stitching",'purse':"dark red velvet-like cloth with a gold cord and gold stitching",'gamble':"very dark plum-black cloth with thick red stitching and a red band"}
BASE="16-bit pixel art game item, an OPEN medieval card booster pack seen from the front, standing upright, the top torn open along the crimped pleats with the flaps folded down, three playing cards with red backs peeking out of the top, a round pressed disc on the front, worn, sober, not shiny, transparent background, made of "
src=f'art/pixellab-cards-boosters/packets/B2/packet_B_{k}_open.png'
im=Image.open(src).convert('RGBA'); c=Image.new('RGBA',(48,148),(0,0,0,0)); c.alpha_composite(im,(1,1)); b=io.BytesIO(); c.save(b,'PNG')
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"init_image_base64":base64.b64encode(b.getvalue()).decode(),"init_image_strength":st,"description":BASE+D[k],"width":48,"height":148,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobs.json';J=json.load(open(jf))
J.setdefault('B_'+k+'open',[]).append(dict(job=A.field(r,'job_id'),seed=seed,init=src,strength=st));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
