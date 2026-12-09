"""Merchant redo: a hooded, cloaked, mysterious trader in the Tower's dark colours, img2img from the first merchant's south view (hero palette), 48 px, 1 gen. python3 art/pixellab-merchant/redo.py <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
seed,st=int(sys.argv[1]),int(sys.argv[2])
src=Image.open('art/handoff/merchant/doll/merchant_south.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
d="pixel art chibi hero, front view, a mysterious hooded trader: a deep dark hood pulled low hiding the upper face in shadow with only the lower face and a short beard visible, a long dark grey-black cloak, the same big backpack with rolled blankets and a purse, dark muted colours, no hat brim, same style and size as the init image, clean dark outline, no background"
r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"low top-down","init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
jf='art/pixellab-merchant/jobs.json';J=json.load(open(jf));J.setdefault('redo',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(J['redo'][-1],[l for l in r.split('\n') if 'cost' in l])
