"""Particle trial post: Apollo snap, crop, sprite sheets, GIFs, tileable fog, board. python3 art/pixellab-particles/post.py"""
import numpy as np,glob,os
from PIL import Image,ImageDraw
R='art/pixellab-particles/raw/';F='art/pixellab-particles/final/'
ap=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGB');PAL=np.array(sorted(set(ap.getdata())))
def snap(im):
    im=im.convert('RGBA');a=np.array(im);rgb=a[...,:3].reshape(-1,3).astype(int)
    d=((rgb[:,None,:]-PAL[None,:,:].astype(int))**2).sum(2);idx=d.argmin(1)
    out=PAL[idx].reshape(a.shape[:2]+(3,)).astype('uint8');al=np.where(a[...,3]>=128,255,0).astype('uint8')
    return Image.fromarray(np.dstack([out,al]),'RGBA')
def frames(k):
    fs=[Image.open(f'{R}a_{k}/get_image_{i}.png') for i in range(4)]+[Image.open(f'{R}a_{k}_i{i}/get_image_0.png') for i in range(4,9)]
    return [snap(f) for f in fs]
def crop_all(fs,pad=1):
    bb=None
    for f in fs:
        b=f.getbbox()
        if b:bb=b if bb is None else (min(bb[0],b[0]),min(bb[1],b[1]),max(bb[2],b[2]),max(bb[3],b[3]))
    bb=(bb[0]-pad,bb[1]-pad,bb[2]+pad,bb[3]+pad);return [f.crop(bb) for f in fs]
def sheet(fs):
    w,h=fs[0].size;s=Image.new('RGBA',(w*len(fs),h),(0,0,0,0))
    for i,f in enumerate(fs):s.paste(f,(i*w,0))
    return s
def gif(fs,path,scale=6,bg=(110,110,120)):
    out=[]
    for f in fs:
        im=f.resize((f.width*scale,f.height*scale),Image.NEAREST);b=Image.new('RGB',im.size,bg);b.paste(im,(0,0),im);out.append(b.convert('P',palette=Image.ADAPTIVE))
    out[0].save(path,save_all=True,append_images=out[1:],duration=120,loop=0)
os.makedirs(F,exist_ok=True)
anim={}
for k in ('leaf_flutter','smoke_rise'):
    fs=crop_all(frames(k));anim[k]=fs;sheet(fs).save(f'{F}{k}_sheet.png');gif(fs,f'{F}{k}.gif')
    for i,f in enumerate(fs):f.save(f'{F}{k}_{i}.png')
st={}
for k in ('leaf1','leaf2','leaf3','smoke','ember','snow','petal','rain'):
    im=snap(Image.open(f'{R}w1_{k}/get_image_0.png'));im=im.crop(im.getbbox());im.save(f'{F}{k}.png');st[k]=im
# fog: keep the soft tones (three pale greys); snap to the Apollo greys, then make it tileable by blending the ends
fog=Image.open(f'{R}w1_fog/get_image_0.png').convert('RGB');a=np.array(fog).astype(float)
lum=a.mean(2);bg=np.median(lum[:4])  # the generated strip sits on a dark ground: the wisp is what is lighter than it
al=np.clip((lum-bg)/(lum.max()-bg+1e-6),0,1)
# four alpha levels, so the strip stays pixel art: 0, 35%, 65%, 100%
lv=np.digitize(al,[0.15,0.4,0.7]);alpha=np.array([0,90,165,235])[lv].astype('uint8')
colour=np.array((199,207,204),'uint8')   # the pale Apollo grey
w=alpha.shape[1];n=12
alf=alpha.astype(float)
for i in range(n):
    t=i/n;alf[:,i]=alf[:,i]*t+alf[:,w-n+i]*(1-t)
alpha=alf[:,:w-n].astype('uint8')
fog_s=Image.fromarray(np.dstack([np.broadcast_to(colour,alpha.shape+(3,)),alpha]),'RGBA');fog_s.save(f'{F}fog_strip.png')
# board
B=Image.new('RGB',(1000,420),(110,110,120));d=ImageDraw.Draw(B);x=10
d.text((10,6),'stills (x4)',fill='white')
for k,im in st.items():
    s=4 if max(im.size)<=24 else 3;im2=im.resize((im.width*s,im.height*s),Image.NEAREST);B.paste(im2,(x,24),im2);d.text((x,12+max(im2.height,20)+16),k,fill='white');x+=max(im2.width,44)+12
d.text((10,150),'animated: leaf flutter, smoke rise (9 frames, x4) and the fog strip tiled 3x',fill='white')
y=170;xx=10
for k,fs in anim.items():
    for f in fs:
        im2=f.resize((f.width*3,f.height*3),Image.NEAREST);B.paste(im2,(xx,y),im2);xx+=im2.width+4
    xx=10;y+=90
tiled=Image.new('RGBA',(fog_s.width*3,fog_s.height),(0,0,0,0))
for i in range(3):tiled.paste(fog_s,(i*fog_s.width,0))
B.paste(tiled,(10,y+10),tiled)
B.save('docs/art/boards/weather-particles.png')
print({k:v.size for k,v in st.items()},{k:fs[0].size for k,fs in anim.items()},fog_s.size)
