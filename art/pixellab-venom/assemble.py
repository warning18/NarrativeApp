"""Venom slash strip (9 frames of 96x96: frame 0 the still), recoloured cream/yellow flash to pale/bright green, Apollo+cores snap, hard alpha; GIF at game size beside today's show_serpent (approximated from its layers). python3 art/pixellab-venom/assemble.py <take>"""
import sys;sys.path.insert(0,'/tmp')
import numpy as np
from PIL import Image
from apollo_remap import remap
take=sys.argv[1];D=f'art/pixellab-venom/raw/{take}/'
H=lambda s:np.array([int(s[i:i+2],16) for i in (0,2,4)])
def fix(im):
    a=np.array(im.convert('RGBA'));op=a[...,3]>=128;rgb=a[...,:3].astype(int)
    lum=rgb.sum(-1);cream=op&(rgb[...,0]>200)&(rgb[...,1]>190)&(rgb[...,2]>110)         # cream / pale yellow flash
    yel=op&(rgb[...,0]>200)&(rgb[...,1]>150)&(rgb[...,2]<110)                              # hot yellow
    a[cream,:3]=H('D0DA91');a[yel,:3]=H('A8CA58')
    r=np.array(remap(Image.fromarray(a),pal='apollo+cores'));r[...,3]=np.where(op,255,0);r[r[...,3]==0,:3]=0;return Image.fromarray(r)
fr=[fix(Image.open(f'{D}f{i}.png')) for i in range(9)]
st=Image.new('RGBA',(96*9,96),(0,0,0,0))
for i,f in enumerate(fr):st.paste(f,(i*96,0))
st.save('art/proposals/venom-slash/fx_venom_slash.png');print(st.size)
# --- GIF at game size, x3, on a dark Tower foe; left today's effect (layers), right the new one
plate=Image.open('art/handoff/tower-full/plate_h1.png').convert('RGBA')
foe=Image.open('art/proposals/foes-south/inquisition_warden_south.png').convert('RGBA');hero=Image.open('assets/visuals/hero_north/warrior.png').convert('RGBA')
def strip(path,w):
    s=Image.open(path).convert('RGBA');n=s.width//w;return [s.crop((i*w,0,(i+1)*w,s.height)) for i in range(n)]
L={'dust':strip('/tmp/fx_dust.png',96),'body':strip('/tmp/fx_serpent_body.png',96),'head':strip('/tmp/fx_serpent_head.png',96),'poison':strip('/tmp/fx_poison.png',64)}
for k,v in L.items():print(k,len(v),v[0].size)
FX,FY=118,301                                   # foe feet on the 180x320 plate
def put(c,im,cx,by,scale=1.0,mirror=False,alpha=1.0):
    if mirror:im=im.transpose(Image.FLIP_LEFT_RIGHT)
    if scale!=1:im=im.resize((int(im.width*scale),int(im.height*scale)),Image.NEAREST)
    if alpha<1:
        a=np.array(im);a[...,3]=(a[...,3]*alpha).astype(np.uint8);im=Image.fromarray(a)
    c.alpha_composite(im,(int(cx-im.width/2),int(by-im.height)))
def today(t):
    c=plate.copy();c.alpha_composite(hero,(60-24,301-45));c.alpha_composite(foe,(FX-24,FY-45-1))
    def lay(name,s,e,dx=0,dy=0,scale=1.0,mirror=False,rise=0,fade=None):
        if t<s or t>=e:return
        k=L[name];i=min(len(k)-1,int((t-s)/(e-s)*len(k)));alpha=1.0
        if fade and t>fade:alpha=max(0,1-(t-fade)/(e-fade))
        put(c,k[i],FX+dx*48,FY+dy*48,scale,mirror,alpha)
    lay('dust',0,500,.35,0,.9);lay('body',100,1500,.5,0,1.2,True,fade=1250);lay('head',420,1250,.2,-.3,1.05,True,fade=1000);lay('poison',700,1400,0,-.5,.8)
    return c
def new(t):
    c=plate.copy();c.alpha_composite(hero,(60-24,301-45));c.alpha_composite(foe,(FX-24,FY-45-1))
    i=min(8,int(t/110));put(c,fr[i],FX,FY-4);return c
crop=lambda c:c.crop((0,190,180,320)).resize((540,390),Image.NEAREST).convert('RGB')
G=[];T=list(range(0,1700,60))
for t in T:
    A=crop(today(t));B=crop(new(t));S=Image.new('RGB',(1090,390),(20,22,26));S.paste(A,(0,0));S.paste(B,(550,0));G.append(S)
G[0].save('docs/art/boards/venom-slash-vs-today.gif',save_all=True,append_images=G[1:],duration=60,loop=0)
# stills of the strip on dark and light
B=Image.new('RGB',(9*100+8,210),(30,34,40))
for i,f in enumerate(fr):B.paste(f.convert('RGB'),(i*100+4,4),f)
bb=Image.new('RGB',(9*100+8,104),(200,190,170))
for i,f in enumerate(fr):bb.paste(f.convert('RGB'),(i*100+4,4),f)
B.paste(bb,(0,106));B.save('docs/art/boards/venom-slash-strip.png')
