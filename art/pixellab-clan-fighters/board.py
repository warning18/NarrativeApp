"""Snap the six clan fighters to Apollo+cores (hard alpha) and build the board. python3 art/pixellab-clan-fighters/board.py"""
import sys;sys.path.insert(0,'/tmp')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from apollo_remap import remap
ks=[('lantern_warden','dominion','Lantern warden'),('vigil_watcher','vigil','Grey Vigil watcher'),('mire_courtier','mire','Mire courtier'),('salt_crow','crows','Salt Crow'),('cinder_blade','compact','Cinder Compact blade'),('ashen_penitent','penitents','Ashen Penitent')]
R='art/pixellab-clan-fighters/raw/';O='art/proposals/clan-fighters/'
def snap(im):
    x=remap(im.convert('RGBA'),pal='apollo+cores');a=np.array(x);a[...,3]=np.where(np.array(im.convert('RGBA'))[...,3]>=128,255,0);a[a[...,3]==0,:3]=0;return Image.fromarray(a)
def save8(im,p):
    a=np.array(im);op=a[...,3]>0;cols,inv=np.unique(a[...,:3][op],axis=0,return_inverse=True)
    q=np.zeros(a.shape[:2],np.uint8);q[op]=inv.reshape(-1)+1
    o=Image.new('P',im.size);pl=[0,0,0]+cols.flatten().tolist();o.putpalette(pl+[0]*(768-len(pl)));o.putdata(q.flatten().tolist());o.save(p,transparency=0);return len(cols)
fig={}
for k,c,n in ks:
    for d in ['east','north']:
        s=snap(Image.open(f'{R}{k}/Idle/rotations/{d}.png'));fig[k,d]=s;print(k,d,save8(s,f'{O}{k}_{d}.png'),'colours')
plate=Image.open('art/handoff/tower-full/plate_h1.png').convert('RGBA')
hero_e=Image.open('assets/visuals/heroes/warrior_stand_east.png').convert('RGBA');hero_n=Image.open('assets/visuals/hero_north/warrior.png').convert('RGBA')
print('hero sizes',hero_e.size,hero_n.size)
def feet(im):
    a=np.array(im)[...,3];return int(np.where(a.any(1))[0].max())
def scene(figs):
    c=plate.copy()
    for im,x in figs:
        c.alpha_composite(im,(x-im.width//2,301-feet(im)-0))
    return c.crop((0,205,180,320)).resize((360,230),Image.NEAREST)
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',13)
RH=240;W=16+90+2*200+2*370+30
B=Image.new('RGB',(W,len(ks)*RH+30),(20,22,26));d=ImageDraw.Draw(B)
d.text((110,6),'east x4  /  north x4',font=F,fill=(231,213,179));d.text((16+90+400+10,6),'joining: hero + ally facing right (x2, plate h1)',font=F,fill=(231,213,179));d.text((16+90+400+380,6),'the party from behind (x2)',font=F,fill=(231,213,179))
for i,(k,c,n) in enumerate(ks):
    y=30+i*RH
    ban=Image.open(f'assets/visuals/banners/clan_{c}.png').convert('RGBA');B.paste(ban.convert('RGB'),(8,y+4)) if False else None
    bb=Image.new('RGBA',(64,128),(20,22,26,255));bb.alpha_composite(ban);B.paste(bb.convert('RGB').resize((64,128)),(8,y+4));d.text((8,y+136),n,font=F,fill=(255,255,255))
    for j,dn in enumerate(['east','north']):
        im=fig[k,dn];t=Image.new('RGBA',(192,192),(45,55,50,255));t.alpha_composite(im.resize((192,192),Image.NEAREST));B.paste(t.convert('RGB'),(90+j*200,y+4))
    sA=scene([(hero_e,70),(fig[k,'east'],42)]);B.paste(sA.convert('RGB'),(16+90+400+10,y+4))
    sB=scene([(hero_n,70),(fig[k,'north'],112)]);B.paste(sB.convert('RGB'),(16+90+400+380,y+4))
B.save('docs/art/boards/clan-fighters.png');print(B.size)
