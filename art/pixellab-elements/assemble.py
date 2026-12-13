"""Element overlays -> strips 1024x64 (8 frames of 128x64, Apollo, hard alpha), test GIFs and board. python3 art/pixellab-elements/assemble.py"""
import numpy as np
from PIL import Image,ImageDraw,ImageFont
R='art/pixellab-elements/raw/';O='art/handoff/elements/'
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA');P=np.unique(np.array(pal).reshape(-1,4)[:,:3],axis=0).astype(int)
def snap(im):
    a=np.array(im.convert('RGBA'));rgb=a[...,:3].astype(int).reshape(-1,3)
    d=((rgb[:,None,:]-P[None])**2).sum(2);a[...,:3]=P[d.argmin(1)].reshape(a.shape[0],a.shape[1],3)
    a[...,3]=np.where(a[...,3]>=128,255,0);a[a[...,3]==0,:3]=0;return Image.fromarray(a)
L=lambda k,i:Image.open(f'{R}{k}_anim/f{i}.png').convert('RGBA')
F={}
F['fire']=[L('fire',i) for i in (3,4,5,6,7,6,5,4)]
F['frost']=[L('frost',i) for i in range(8)]
# shock: the animated bolt, placed twice (left, mirrored right), crackling out of phase
def bolt(i):
    from scipy import ndimage as nd
    im=L('shock',i);a=np.array(im)[...,3]>=128;lab,n=nd.label(a,structure=np.ones((3,3)))
    if n==0:return im.crop(im.getbbox())
    big=1+np.argmax(nd.sum(a,lab,range(1,n+1)))
    m=nd.binary_dilation(lab==big,iterations=2);arr=np.array(im);arr[~m,3]=0;im=Image.fromarray(arr);return im.crop(im.getbbox())
sh=[]
for i in range(8):
    c=Image.new('RGBA',(128,64),(0,0,0,0))
    for side,j in (('l',i),('r',(i+3)%8)):
        b=bolt(j);s=min(60/b.height,1.0);b=b.resize((max(1,int(b.width*s)),max(1,int(b.height*s))),Image.NEAREST)
        if side=='r':b=b.transpose(Image.FLIP_LEFT_RIGHT);c.alpha_composite(b,(128-b.width-10,(64-b.height)//2))
        else:c.alpha_composite(b,(10,(64-b.height)//2))
    sh.append(c)
F['shock']=sh
S={}
for k,v in F.items():
    fr=[snap(f) for f in v];S[k]=fr
    s=Image.new('RGBA',(128*8,64),(0,0,0,0))
    for i,f in enumerate(fr):s.paste(f,(i*128,0))
    s.save(f'{O}fx_element_{k}.png')
# test gifs
bg=Image.open('assets/visuals/fight_plates/cityroad.png').convert('RGBA');bg=bg.resize((412,int(bg.height*412/bg.width)),Image.NEAREST)
fnt=ImageFont.truetype('assets/fonts/PixelifySans-SemiBold.ttf',30)
W={'fire':('BURNING!',(165,48,48)),'shock':('SHOCKED!',(240,200,60)),'frost':('FROZEN!',(60,110,170))}
def word(t,col,size=(384,192)):
    im=Image.new('RGBA',size,(0,0,0,0));d=ImageDraw.Draw(im);tw=d.textlength(t,font=fnt)
    x=(size[0]-tw)/2;y=size[1]/2-20
    for dx in (-3,-2,-1,0,1,2,3):
        for dy in (-3,-2,-1,0,1,2,3):
            if dx or dy:d.text((x+dx,y+dy),t,font=fnt,fill=col+(255,))
    d.text((x,y),t,font=fnt,fill=(255,255,255,255));return im
rows=[]
for k in ('fire','shock','frost'):
    frs=[]
    for i in range(8):
        c=bg.crop((0,40,412,260)).copy();ov=S[k][i].resize((384,192),Image.NEAREST)
        c.alpha_composite(ov,(14,14));c.alpha_composite(word(W[k][0],W[k][1]),(14,14));frs.append(c.convert('RGB'))
    frs[0].save(f'docs/art/boards/element-{k}-test.gif',save_all=True,append_images=frs[1:],duration=120,loop=0);rows.append(frs)
B=Image.new('RGB',(412*3,220*2),(30,30,40))
for c,k in enumerate(rows):
    B.paste(k[0],(c*412,0));B.paste(k[3],(c*412,220))
B.save('docs/art/boards/element-overlays.png')
