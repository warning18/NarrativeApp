"""Crop frames back to the sprite canvas, snap to the sprite's own palette, frame 0 = the live still; strips, board, GIF. python3 art/pixellab-bossanim/assemble.py <foe> <clip>=<take> ..."""
import sys,os,json,numpy as np
from PIL import Image,ImageDraw,ImageFont
foe=sys.argv[1];takes=dict(a.split('=') for a in sys.argv[2:])
src=Image.open(f'assets/visuals/fighters/{foe}_idle_west.png').convert('RGBA');w,h=src.size
a=np.array(src);cols=np.unique(a[a[...,3]>=128][:,:3],axis=0).astype(int)
O=f'art/handoff/boss-anim/';os.makedirs(O,exist_ok=True)
def snap(im):
    x=np.array(im.convert('RGBA'));rgb=x[...,:3].astype(int).reshape(-1,3)
    d=((rgb[:,None,:]-cols[None])**2).sum(2);x[...,:3]=cols[d.argmin(1)].reshape(x.shape[0],x.shape[1],3)
    x[...,3]=np.where(x[...,3]>=128,255,0);x[x[...,3]==0,:3]=0;return Image.fromarray(x)
ox,oy=(64-w)//2,(64-h)//2
foot=lambda im:int(np.where(np.array(im)[...,3]>0)[0].max())
f=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12)
B=Image.new('RGB',(9*130+10,len(takes)*150+10),(40,60,70));d=ImageDraw.Draw(B)
for r,(clip,take) in enumerate(takes.items()):
    fr=[]
    for i in range(9):
        im=Image.open(f'art/pixellab-bossanim/raw/{foe}_{clip}_{take}/f{i}.png').convert('RGBA').crop((ox,oy,ox+w,oy+h))
        fr.append(snap(im))
    fr[0]=src.copy()
    feet0=foot(src);print(clip,'feet rows',[foot(x) for x in fr],'live',feet0)
    st=Image.new('RGBA',(w*9,h),(0,0,0,0))
    for i,x in enumerate(fr):st.paste(x,(i*w,0))
    st.save(f'{O}{foe}_{clip}_west_9f.png')
    for i,x in enumerate(fr):B.paste(x.resize((120,120),Image.NEAREST),(i*130+5,r*150+25),x.resize((120,120),Image.NEAREST));d.text((i*130+5,r*150+8),f'{clip} {i}',font=f,fill='white')
    seq=fr+fr[-2:0:-1] if clip=='idle' else fr
    g=[]
    for x in seq:
        c=Image.new('RGBA',(w*4,h*4),(40,60,70,255));c.alpha_composite(x.resize((w*4,h*4),Image.NEAREST));g.append(c.convert('RGB'))
    g[0].save(f'docs/art/boards/boss-anim-{foe}-{clip}.gif',save_all=True,append_images=g[1:],duration=160 if clip=='idle' else 100,loop=0)
B.save(f'docs/art/boards/boss-anim-{foe}.png')
