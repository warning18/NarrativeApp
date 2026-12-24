"""Low-strength shading pass on a code-painted costume character. python3 shade.py <id> <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
D={'3a':"chibi pixel art hunter seen in profile facing left, dark brown skin, a wide ragged straw crown with loose fibres, gold dots on the face, a yellow-brown bamboo collar, a dark brown tunic with vertical spotted strips, a silver bead strap across the chest, a long spear and a small round brown shield held low, same shapes and colours, add shading and volume, clean thick outline, flat colours"}
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
init=Image.open(f'art/pixellab-costume/paint/{k}.png').convert('RGBA')
r=A.call('create_image_pixflux',{"description":D[k],"width":64,"height":64,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-costume/jobs.json';J=json.load(open(jf));J.setdefault(k+'_paint',[]).append(dict(job=A.field(r,'job_id'),seed=seed,st=st,base='paint'));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
