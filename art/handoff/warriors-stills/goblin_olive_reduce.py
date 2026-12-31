import numpy as np
from PIL import Image
from collections import Counter
src=Image.open('/home/user/NarrativeApp/art/handoff/warriors-stills/goblin_olive_still.png').convert('RGBA')
bb=src.getbbox(); fig=src.crop(bb); a=np.array(fig); H,W=a.shape[:2]
INK=(9,10,20)
def reduce(th):
    tw=round(W*th/H); out=np.zeros((th,tw,4),np.uint8)
    for j in range(th):
        for i in range(tw):
            y0,y1=j*H/th,(j+1)*H/th; x0,x1=i*W/tw,(i+1)*W/tw
            c=Counter(); tot=0
            for y in range(int(y0),min(H,int(np.ceil(y1)))):
                for x in range(int(x0),min(W,int(np.ceil(x1)))):
                    wy=min(y+1,y1)-max(y,y0); wx=min(x+1,x1)-max(x,x0); w=wy*wx
                    p=tuple(a[y,x]); 
                    if p[3]==0: c[(0,0,0,0)]+=w
                    else:
                        # outline & rare small features get a boost
                        lum=sum(p[:3]); boost=1.25 if lum<80 else 1.0
                        if lum>500: boost=1.6   # eye whites/tusk
                        if p[:3] in [(222,158,65),(115,190,211),(79,143,186),(190,119,43)]: boost=1.8 # goggles
                        c[p]+=w*boost
                    tot+=w
            p=c.most_common(1)[0][0]; out[j,i]=p
    return Image.fromarray(out)
for th in (38,34):
    reduce(th).save(f'/tmp/gs/g{th}.png')
