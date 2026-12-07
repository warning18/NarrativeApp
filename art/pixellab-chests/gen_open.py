"""Open chests by img2img from the closed ones: python3 art/pixellab-chests/gen_open.py <kind> <strength> <seed>"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');sys.path.insert(0,'art/pixellab-chests');import batchA_gen as A
from gen import pal_img,b64
from PIL import Image
k,st,seed=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
J=json.load(open('art/pixellab-chests/jobs.json'));src=Image.open(f'art/pixellab-chests/raw/{k}_0/get_image_0.png').convert('RGBA')
bg=Image.new('RGBA',src.size,(0,0,0,0));bg.alpha_composite(src)
d="dark pixel art game item, ink look, the same treasure chest seen from the front, now with its lid thrown wide open and tilted back, a pile of cream light and cream coins glowing inside, flat bold shapes, muted black, dark grey, pewter, cream and deep red, thick dark outline, no text, no background"
r=A.call('create_image_pixflux',{"description":d,"width":64,"height":48,"no_background":True,"init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal_img()),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
J.setdefault(k+'_open',[]).append(A.field(r,'job_id'));json.dump(J,open('art/pixellab-chests/jobs.json','w'));print(k,J[k+'_open'][-1])
