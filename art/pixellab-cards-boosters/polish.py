"""Hand-painted polish of the hero frame ornaments (image-to-image on the code frame), 1 gen per call: python3 polish.py <A|B> <rare|legendary> <seed> <strength>"""
import sys,json,os,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
f,r,seed,st=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
D={'rare':"a medieval trading card frame seen flat from the front, an empty rectangular border with a EMPTY transparent centre, hand-painted bronze and copper metal with big ornate round corner bosses and a medallion on the top and bottom edge, dark ink outline, worn, warm, not shiny, no text, nothing inside the border",
'legendary':"a medieval trading card frame seen flat from the front, an empty rectangular border with a EMPTY transparent centre, hand-painted gold with a tall crowned crest at the top and the bottom, crown-shaped corners and small finials on the sides, dark ink outline, worn, warm, not shiny, no text, nothing inside the border"}[r]
src=f'art/pixellab-cards-boosters/frames2/frame_{f}_{r}.png'
init=base64.b64encode(open(src,'rb').read()).decode()
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
res=A.call('create_image_pixflux',{"init_image_base64":init,"init_image_strength":st,"description":D,"width":104,"height":172,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobs.json';J=json.load(open(jf))
J.setdefault(f'F_{f}_{r}',[]).append(dict(job=A.field(res,'job_id'),seed=seed,init=src,strength=st));json.dump(J,open(jf,'w'));print(f,r,seed,st,[l for l in res.split('\n') if 'cost' in l or 'rror' in l])
