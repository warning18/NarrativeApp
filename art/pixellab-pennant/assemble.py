"""Pennant strip: cloth from the painted still, flame band from the animation (frames 0-4, ping-pong), caps identical on all frames, flame edge made periodic, swallow-tail on the right cap, pressed variant. Outputs art/handoff/pennant/."""
import os,numpy as np
from PIL import Image,ImageDraw,ImageFont
R='art/pixellab-pennant/raw/';O='art/handoff/pennant/';os.makedirs(O,exist_ok=True)
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA');P=np.unique(np.array(pal).reshape(-1,4)[:,:3],axis=0).astype(int)
def snap(im):
    a=np.array(im.convert('RGBA'));rgb=a[...,:3].astype(int).reshape(-1,3)
    d=((rgb[:,None,:]-P[None])**2).sum(2);n=P[d.argmin(1)].reshape(a.shape[0],a.shape[1],3)
    a[...,:3]=n;a[...,3]=np.where(a[...,3]>=128,255,0);a[a[...,3]==0,:3]=0;return Image.fromarray(a)
W,H=180,32;CAP=10;BAND=9
fr=[Image.open(R+'anim/f%d.png'%i).convert('RGBA') for i in range(5)]
seq=[0,1,2,3,4,3,2,1];base=np.array(fr[0])
out=[]
for s in seq:
    a=np.array(fr[s]).copy()
    # cloth below the flame band is the still's cloth (frame 0): calm and identical
    a[BAND:]=base[BAND:]
    # periodic flame band in the middle
    P_=148;mid=a[:BAND,CAP:W-CAP].copy()
    mid[:,P_:]=mid[:,:mid.shape[1]-P_]
    a[:BAND,CAP:W-CAP]=mid
    # caps from frame 0
    a[:,:CAP]=base[:,:CAP];a[:,W-CAP:]=base[:,W-CAP:]
    # swallow-tail notch on the right cap (cloth rows)
    cx=W-1
    for k in range(7):
        rows=range(15-k+0,17+k) if False else range(BAND+ (H-BAND)//2-(6-k)*0 , BAND+(H-BAND)//2)
    out.append(a)
# notch: same on all frames
for a in out:
    mid_r=(BAND+H)//2
    for k in range(7):
        x=W-1-k;half=max(0,5-k)+ (0)
        # V cut: wide at the edge, narrowing inward
        for y in range(mid_r-(7-k)*1,mid_r+(7-k)*1):
            if y<H-2:a[y,x,3]=0
fr8=[snap(Image.fromarray(a)) for a in out]
strip=Image.new('RGBA',(W*8,H),(0,0,0,0))
for i,f in enumerate(fr8):strip.paste(f,(i*W,0))
strip.save(O+'pennant_strip.png');fr8[0].save(O+'pennant_still.png')
# pressed: cloth darker, flames dimmer
def dark(im):
    a=np.array(im).astype(float);a[...,:3]*=0.72;return snap(Image.fromarray(a.astype('uint8')))
ps=Image.new('RGBA',(W*8,H),(0,0,0,0))
for i,f in enumerate(fr8):ps.paste(dark(f),(i*W,0))
ps.save(O+'pennant_pressed_strip.png');dark(fr8[0]).save(O+'pennant_pressed_still.png')
# test gif
bg=Image.open('assets/visuals/fight_plates/cityroad.png').convert('RGBA')
fnt=ImageFont.truetype('assets/fonts/PixelifySans-SemiBold.ttf',24)
def nine(src,w,h):
    c=CAP;im=Image.new('RGBA',(w,h),(0,0,0,0));sw=src.width
    im.alpha_composite(src.crop((0,0,c,H)).resize((c*2,H*2),Image.NEAREST),(0,0))
    im.alpha_composite(src.crop((sw-c,0,sw,H)).resize((c*2,H*2),Image.NEAREST),(w-c*2,0))
    im.alpha_composite(src.crop((c,0,sw-c,H)).resize((w-4*c,H*2),Image.NEAREST),(c*2,0));return im
def frame(i,w,pressed=False):
    src=(ps if pressed else strip).crop((i*W,0,(i+1)*W,H))
    b=nine(src,w,H*2);d=ImageDraw.Draw(b);t='Enter Battle';tw=d.textlength(t,font=fnt)
    x=(w-tw)/2-14;d.text((x,13),t,font=fnt,fill=(231,225,205,255))
    # crossed swords
    sx=int(x+tw+10);sy=34
    for dx,dy in ((0,0),):
        d.line([(sx,sy+16),(sx+18,sy-2)],fill=(231,225,205,255),width=3);d.line([(sx,sy-2),(sx+18,sy+16)],fill=(231,225,205,255),width=3)
    return b
fs=[]
for i in seq:
    c=bg.resize((412,int(bg.height*412/bg.width)),Image.NEAREST).crop((0,0,412,300)) if True else None
    c=c.copy()
    for w,yy in ((412-24,60),(600-0,150)):
        pass
    b1=frame(i,388);c.alpha_composite(b1,(12,40))
    b2=frame(i,600).crop((0,0,412,64)) ;fs.append(c.convert('RGB'))
fs[0].save(O+'../../../docs/art/boards/pennant-test.gif',save_all=True,append_images=fs[1:],duration=110,loop=0)
print('ok')
