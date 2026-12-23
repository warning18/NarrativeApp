"""Void hound front, darker and more terrible: pixflux 60x60, a dark Apollo subset forced. python3 art/pixellab-foes-redo/hound2.py <seed> <strength 0=no init>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
H="090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 EBEDE9 241527 DE9E41 CF573C".split()
pal=Image.new('RGB',(len(H)*16,16))
for i,h in enumerate(H):pal.paste(tuple(int(h[j:j+2],16) for j in (0,2,4)),(i*16,0,i*16+16,16))
pal.save('art/pixellab-foes-redo/hound_palette.png')
D="pixel art game sprite, a terrifying void hound seen from the front on four legs, a gaunt near-black body with visible ribs and sharp shoulder bones, ragged edges of black smoke, wide open jaws full of white teeth, burning orange eyes, no collar, no ears like horns, the legs and back dissolving into black smoke, menacing and dark, thick black outline"
seed=int(sys.argv[1]);st=int(sys.argv[2])
p={"description":D,"width":60,"height":60,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","view":"low top-down","direction":"south","seed":seed}
if st:p["init_image_base64"]=b64(Image.open('art/pixellab-foes-redo/raw/hound_2.png').convert('RGBA'));p["init_image_strength"]=st
r=A.call('create_image_pixflux',p)
jf='art/pixellab-foes-redo/jobs.json';J=json.load(open(jf));J.append({'k':'hound','seed':seed,'st':st,'job':A.field(r,'job_id')});json.dump(J,open(jf,'w'));print('hound',seed,st,[l for l in r.split('\n') if 'cost' in l])
