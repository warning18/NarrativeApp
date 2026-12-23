"""Crop back, snap to the still's own palette, frame 0 = the still, despeckle; 8-frame strips, GIFs, one board. python3 art/pixellab-clan-fighters/idle_assemble.py"""
import json,numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy import ndimage as ndi
ks=['lantern_warden','vigil_watcher','mire_courtier','salt_crow','cinder_blade','ashen_penitent'];J=json.load(open('art/pixellab-clan-fighters/idle/jobs.json'))
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12);N=8
def despeck(im):
    x=np.array(im);m=x[...,3]>0;lab,n=ndi.label(m,structure=np.ones((3,3)));sz=ndi.sum(m,lab,range(1,n+1));big=max(sz) if n else 0
    for i,s in enumerate(sz,1):
        if s<=6 and big>200:x[lab==i]=0
    return Image.fromarray(x)
foot=lambda im:int(np.where(np.array(im)[...,3]>0)[0].max())
B=Image.new('RGB',(N*(48*3+6)+8,len(ks)*(48*3+22)+4),(40,60,70));d=ImageDraw.Draw(B)
for r,k in enumerate(ks):
    e=J[k][0];ox,oy=e['off'];w,h=e['size'];src=Image.open(f'art/proposals/clan-fighters/{k}_east.png').convert('RGBA')
    a=np.array(src);cols=np.unique(a[a[...,3]>=128][:,:3],axis=0).astype(int)
    def snap(im):
        x=np.array(im.convert('RGBA'));rgb=x[...,:3].astype(int).reshape(-1,3);dd=((rgb[:,None,:]-cols[None])**2).sum(2);x[...,:3]=cols[dd.argmin(1)].reshape(x.shape[0],x.shape[1],3)
        x[...,3]=np.where(x[...,3]>=128,255,0);x[x[...,3]==0,:3]=0;return Image.fromarray(x)
    sm=np.array(src)[...,3]>0;keep=ndi.binary_dilation(sm,iterations=2)
    ys=np.where(sm.any(1))[0];top=ys.min();head=int(top+0.42*(ys.max()-top))
    if k in ('lantern_warden','vigil_watcher','cinder_blade','mire_courtier'):keep[:head]=ndi.binary_dilation(sm,iterations=1)[:head]   # no breath puff around the head and shoulders
    tight=keep.copy();tight[:head]=sm[:head]
    pale=ndi.binary_dilation(sm,iterations=1)
    def clip(im,i=0):
        x=np.array(im);m=keep.copy()
        if k in ('lantern_warden','vigil_watcher') and i>=3:m=tight.copy()           # no puff at the mouth: the head keeps exactly the still's outline
        x[~m]=0
        if k=='lantern_warden' and i>=3:
            lum=x[...,:3].astype(int).sum(-1);x[(~pale)&(lum>600)]=0               # the white blob that drifts off the hand
        return Image.fromarray(x)
    fr=[clip(despeck(snap(Image.open(f'art/pixellab-clan-fighters/idle/raw/{k}_0/f{i}.png').convert('RGBA').crop((ox,oy,ox+w,oy+h)))),i) for i in range(N)];fr[0]=src.copy()
    print(k,'feet',[foot(x) for x in fr],'still',foot(src),'px',[int((np.array(x)[...,3]>0).sum()) for x in fr])
    st=Image.new('RGBA',(w*N,h),(0,0,0,0))
    for i,x in enumerate(fr):st.paste(x,(i*w,0))
    st.save(f'art/proposals/clan-fighters/{k}_idle_east_8f.png')
    seq=fr+fr[-2:0:-1];g=[]
    for x in seq:
        c=Image.new('RGBA',(w*4,h*4),(40,60,70,255));c.alpha_composite(x.resize((w*4,h*4),Image.NEAREST));g.append(c.convert('RGB'))
    g[0].save(f'docs/art/boards/clan-idle-{k}.gif',save_all=True,append_images=g[1:],duration=160,loop=0)
    d.text((6,r*(48*3+22)+2),k,font=F,fill='white')
    for i,x in enumerate(fr):
        b=x.resize((w*3,h*3),Image.NEAREST);B.paste(b,(i*(w*3+6)+4,r*(w*3+22)+18),b)
B.save('docs/art/boards/clan-idles.png');print(B.size)
