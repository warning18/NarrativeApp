"""Rocky frame v2: one 180x400 image, img2img from a code-drawn init (rock masses, pink key centre), Apollo forced. python3 art/pixellab-border/gen2.py [seed] [strength]"""
import sys,json,io,base64,os,random,math
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
import numpy as np
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
W,Hh=180,400
def init(seed=1):
    r=random.Random(seed);n=lambda L:[r.random() for _ in range(L)]
    # depth along each side: smooth-ish noise, bigger and more irregular
    def prof(L,base):
        k=[r.uniform(-1,1) for _ in range(L//6+3)]
        out=[]
        for i in range(L):
            a=i/6;j=int(a);f=a-j;v=k[j]*(1-f)+k[j+1]*f
            out.append(base+9*v+r.choice((-1,0,0,1)))
        return out
    top=prof(W,16);bot=prof(W,16);left=prof(Hh,13);right=prof(Hh,13)
    img=np.zeros((Hh,W,3),np.uint8);img[:]=H('DF84A5')
    dark=[H('10141F'),H('151D28'),H('202E37'),H('394A50')]
    for y in range(Hh):
        for x in range(W):
            d=min(y-top[x],bot[x]-(Hh-1-y)) if False else None
            rock=y<top[x] or (Hh-1-y)<bot[x] or x<left[y] or (W-1-x)<right[y]
            for cx,cy in((0,0),(W-1,0),(0,Hh-1),(W-1,Hh-1)):
                if math.hypot(x-cx,y-cy)<44+6*math.sin(x*.7+y*.5):rock=True
            if rock:
                # lumpy tone: coarse blocks
                t=((x//7)*7+(y//5)*13+(x//11)*(y//9))%7
                img[y,x]=dark[0 if t<3 else 1 if t<5 else 2 if t<6 else 3]
    return Image.fromarray(img)
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
if __name__=='__main__':
    seed=int(sys.argv[1]) if len(sys.argv)>1 else 801;st=int(sys.argv[2]) if len(sys.argv)>2 else 140
    ii=init(seed);os.makedirs('art/pixellab-border/raw',exist_ok=True);ii.save(f'art/pixellab-border/raw/init_{seed}.png')
    pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
    T="dark pixel art game foreground frame, ink look, a rough jagged cave rock wall seen from inside the Tower, big irregular dark stone masses framing the picture on all four sides, thicker in the corners, cool blue-grey stone in a few flat tones with deep black shadows and cracks, a faint warm amber rim light on the inner edges of the rock, the middle area a plain flat pink, no objects, no text, no people"
    r=A.call('create_image_pixflux',{"description":T,"width":W,"height":Hh,"no_background":False,"init_image_base64":b64(ii),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
    jf='art/pixellab-border/jobs2.json';jobs=json.load(open(jf)) if os.path.exists(jf) else []
    jobs.append({'seed':seed,'strength':st,'job':A.field(r,'job_id')});json.dump(jobs,open(jf,'w'));print(jobs[-1])
