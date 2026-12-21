"""Rare merchants sheets: keeper frames (feet anchored), pole moved off the figure, banner sway by code, 8-bit palette PNG. python3 art/pixellab-rare/assemble.py"""
import sys,math,numpy as np
sys.path.insert(0,'art/pixellab-rare')
import compose as Cm
from PIL import Image,ImageDraw,ImageFont
R='art/pixellab-rare/raw/';O='art/handoff/merchant-rare/'
W,H=64,84
SRC={'scribe':('scribe',R+'t_scribe_red.png',R+'banner_scribe_0.png'),'knot':('knot_mender',R+'keeper_knot_0.png',R+'t_knotbanner_0.png'),'reli':('reliquarist',R+'t_reli_0.png',R+'banner_reli_0.png')}
PICK=[1,2,4,5,7,8]
def save_p8(im,path):
    a=np.array(im.convert('RGBA'));a[a[...,3]==0]=0
    flat=a.reshape(-1,4);u,inv=np.unique(flat,axis=0,return_inverse=True)
    assert len(u)<=256,len(u)
    pal=Image.new('P',im.size);pal.putpalette([c for px in u for c in px[:3]]+[0]*(768-3*len(u)))
    pal.putdata(inv.reshape(-1).tolist());pal.info['transparency']=bytes(int(px[3]) for px in u)
    pal.save(path,transparency=bytes(int(px[3]) for px in u),optimize=True)
def sway(cloth,i,n=6,amp=1.6):
    c=np.array(cloth);o=np.zeros_like(c)
    for y in range(c.shape[0]):
        sh=int(round(amp*(y/c.shape[0])*math.sin(2*math.pi*i/n+y*0.12)))
        for x in range(c.shape[1]):
            nx=x+sh
            if 0<=nx<c.shape[1]:o[y,nx]=c[y,x]
    return Image.fromarray(o)
def frame(kimg,i,cloth,px,dy=0):
    C=Image.new('RGBA',(W,H),(0,0,0,0));C.alpha_composite(kimg,(0,dy))
    d=ImageDraw.Draw(C);wood=(54,38,28,255);wood2=(88,64,44,255);iron=(40,44,52,255);top=8
    d.rectangle((px,top,px+1,H-4),fill=wood);d.line((px+1,top,px+1,H-4),fill=wood2)
    d.rectangle((px-14,top-2,px+16,top-1),fill=iron);d.rectangle((px-15,top-3,px-15,top),fill=wood2);d.rectangle((px+17,top-3,px+17,top),fill=wood2);d.rectangle((px-1,top-5,px+2,top-3),fill=wood2)
    C.alpha_composite(sway(cloth,i),(px-13,top));return C
f=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',11)
B=Image.new('RGB',(6*200+10,6*270),(60,70,80));d=ImageDraw.Draw(B);row=0
for k,(mid,kp,bp) in SRC.items():
    src=np.array(Image.open(kp).convert('RGBA'));cols=np.unique(src[src[...,3]>=128][:,:3],axis=0).astype(int)
    cloth=Cm.cloth_of(bp)
    def snap(im):
        x=np.array(im.convert('RGBA'));rgb=x[...,:3].astype(int).reshape(-1,3);dd=((rgb[:,None,:]-cols[None])**2).sum(2);x[...,:3]=cols[dd.argmin(1)].reshape(x.shape[0],x.shape[1],3)
        x[...,3]=np.where(x[...,3]>=128,255,0);x[x[...,3]==0,:3]=0;return Image.fromarray(x)
    clips={}
    for clip in('idle','walk'):
        fr=[snap(Image.open(f'{R}anim_{k}_{clip}_0/f{i}.png').convert('RGBA')) for i in PICK]
        clips[clip]=fr
    allbb=[np.array(x)[...,3]>0 for c in clips.values() for x in c]
    wmax=max(int(np.where(b.any(0))[0].max()-np.where(b.any(0))[0].min()+1) for b in allbb)
    px=min(2+wmax+3,48)
    for clip,fr in clips.items():
        out=[]
        for i,x in enumerate(fr):
            bb=np.array(x)[...,3]>0;ys=np.where(bb.any(1))[0];xs=np.where(bb.any(0))[0]
            crop=x.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
            kimg=Image.new('RGBA',(W,H),(0,0,0,0));x0=2+(wmax-crop.width)//2;y0=H-1-crop.height
            kimg.alpha_composite(crop,(x0,y0));out.append(frame(kimg,i,cloth,px))
        sheet=Image.new('RGBA',(W*6,H),(0,0,0,0))
        for i,x in enumerate(out):sheet.paste(x,(i*W,0))
        save_p8(sheet,f'{O}merchant_{mid}_{clip}_east.png')
        for i,x in enumerate(out):
            b=x.resize((192,252),Image.NEAREST);B.paste(b,(i*200+4,row*270+14),b)
        d.text((4,row*270),f'{mid} {clip}',font=f,fill='white');row+=1
        g=[]
        for x in (out+out[-2:0:-1] if clip=='idle' else out):
            c=Image.new('RGBA',(W*3,H*3),(60,70,80,255));c.alpha_composite(x.resize((W*3,H*3),Image.NEAREST));g.append(c.convert('RGB'))
        g[0].save(f'docs/art/boards/merchant-{mid}-{clip}.gif',save_all=True,append_images=g[1:],duration=167 if clip=='idle' else 125,loop=0)
B.save('docs/art/boards/rare-merchants-sheets.png');print('ok')
