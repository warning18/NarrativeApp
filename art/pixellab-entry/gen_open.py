"""Door keyframes by img2img from the still (180x320): python3 art/pixellab-entry/gen_open.py <name> <strength> <seed> "<description>" """
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');sys.path.insert(0,'art/pixellab-entry');import batchA_gen as A
from gen import PAL,pal_img,b64
from PIL import Image
name,st,seed,desc=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4]
J=json.load(open('art/pixellab-entry/jobs.json'));src=Image.open(f'art/pixellab-entry/raw/still_{len(J["still"])-1}/get_image_0.png').convert('RGB')
r=A.call('create_image_pixflux',{"description":desc,"width":180,"height":320,"no_background":False,"init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal_img()),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
J.setdefault(name,[]).append(A.field(r,'job_id'));json.dump(J,open('art/pixellab-entry/jobs.json','w'));print(name,J[name][-1])
