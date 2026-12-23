"""Pouch A (leather drawstring), UX-3 sizes: loot 56x72 canvas, feet row 70. pixflux, Apollo forced, 1 gen a try. python3 art/pixellab-pouch/gen.py closed <seed> <strength>"""
import sys,json,io,base64,os,numpy as np
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
def concept_init():
    im=Image.open('/tmp/pouchref/concepts.png').convert('RGBA');crop=im.crop((12,15,135,168))
    art=crop.resize((41,51),Image.NEAREST);a=np.array(art);bg=np.array([30,30,40])
    m=(np.abs(a[...,:3].astype(int)-bg).sum(-1)<=12);a[m,3]=0
    # empty the medallion: dark ink pixels inside the cream disc become cream
    cream=np.array([0xE7,0xD5,0xB3]);cy,cx=33,21
    Y,X=np.mgrid[0:51,0:41];disc=((X-cx)**2/15.0**2+(Y-cy)**2/13.0**2)<=1
    dark=(a[...,:3].astype(int).sum(-1)<300)|((a[...,0]>120)&(a[...,1]<60))
    a[disc&dark&(a[...,3]>0),:3]=cream
    art=Image.fromarray(a);big=art.resize((50,61),Image.NEAREST)
    canvas=Image.new('RGBA',(56,72),(0,0,0,0));canvas.alpha_composite(big,(3,10));return canvas
if __name__=='__main__':
    state,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
    init=concept_init();os.makedirs('art/pixellab-pouch/raw',exist_ok=True);init.save('art/pixellab-pouch/init_closed.png')
    D="pixel art game item, one round leather drawstring pouch seen from the front, a soft round bulging sack of tan brown leather with two tones of shading (light from the top left), a short flared neck tied with a thin cream string and a small red tag hanging from the knot, a plain empty round cream medallion on the lower belly with nothing drawn on it, a 1 pixel dark outline, flat colours, no dithering, no shadow, centred, the top ten rows empty"
    r=A.call('create_image_pixflux',{"description":D,"width":56,"height":72,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"flat shading","detail":"low detail","seed":seed})
    jf='art/pixellab-pouch/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else []
    J.append({'state':state,'seed':seed,'st':st,'job':A.field(r,'job_id')});json.dump(J,open(jf,'w'));print(state,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
