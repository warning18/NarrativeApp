import sys;sys.path.insert(0,'/tmp')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from apollo_remap import remap
R='art/pixellab-foes-six/raw/'
def save8(im,p):
    a=np.array(im.convert('RGBA'));a[...,3]=np.where(a[...,3]>=128,255,0);op=a[...,3]>0;cols,inv=np.unique(a[...,:3][op],axis=0,return_inverse=True)
    q=np.zeros(a.shape[:2],np.uint8);q[op]=inv.reshape(-1)+1;o=Image.new('P',im.size);pl=[0,0,0]+cols.flatten().tolist();o.putpalette(pl+[0]*(768-len(pl)));o.putdata(q.flatten().tolist());o.save(p,transparency=0);return len(cols)
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',13)
foes=[('bone_sexton','Bone Sexton'),('catacomb_ghoul','Catacomb Ghoul'),('drowned_pilgrim','Drowned Pilgrim'),('hollow_reflection','Hollow Reflection'),('unmade_knight','Unmade Knight')]
plate=Image.open('art/handoff/tower-full/plate_h1.png').convert('RGBA');hero=Image.open('assets/visuals/hero_north/warrior.png').convert('RGBA')
ex=Image.open('art/proposals/foes-south/inquisition_warden_south.png').convert('RGBA')
def bb(im):
    a=np.array(im)[...,3];ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0];return im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
RH=205;B=Image.new('RGB',(16+200+200+400,len(foes)*RH+30),(20,22,26));d=ImageDraw.Draw(B)
d.text((16,6),'west x4',font=F,fill=(231,213,179));d.text((216,6),'south x4',font=F,fill=(231,213,179));d.text((416,6),'game size x2: the party from behind, the foe, an existing foe (Inquisition warden)',font=F,fill=(231,213,179))
for i,(k,n) in enumerate(foes):
    y=30+i*RH;W={};
    for dn in ['west','south']:
        im=Image.open(f'{R}{k}/Idle/rotations/{dn}.png').convert('RGBA');W[dn]=im;print(k,dn,save8(im,f'art/proposals/foes-six/{k}_{dn}.png'),'colours')
        t=Image.new('RGBA',(192,192),(45,55,50,255));t.alpha_composite(im.resize((192,192),Image.NEAREST));B.paste(t.convert('RGB'),(16+(0 if dn=='west' else 200),y+4))
    d.text((18,y+176),n,font=F,fill=(255,255,255))
    c=plate.copy();hb=bb(hero);fb=bb(W['south']);eb=bb(ex)
    c.alpha_composite(hb,(60-hb.width//2,301-hb.height));c.alpha_composite(fb,(104-fb.width//2,301-fb.height));c.alpha_composite(eb,(142-eb.width//2,301-eb.height))
    B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB').crop((0,0,360,200)),(416+6,y+4))
B.save('docs/art/boards/foes-six.png');print(B.size)
# penitent redo board
cl=['lantern_warden','vigil_watcher','mire_courtier','salt_crow','cinder_blade','ashen_penitent']
snap=lambda im:Image.fromarray(np.where(True,np.array(remap(im.convert('RGBA'),pal='apollo+cores')),0)) 
def sn(im):
    x=np.array(im.convert('RGBA'));r=np.array(remap(im.convert('RGBA'),pal='apollo+cores'));r[...,3]=np.where(x[...,3]>=128,255,0);r[r[...,3]==0,:3]=0;return Image.fromarray(r)
new=sn(Image.open(R+'ashen_penitent2/Idle/rotations/east.png'));newn=sn(Image.open(R+'ashen_penitent2/Idle/rotations/north.png'))
print('new penitent',save8(new,'art/proposals/clan-fighters/ashen_penitent2_east.png'),save8(newn,'art/proposals/clan-fighters/ashen_penitent2_north.png'))
names=['Lantern warden','Grey Vigil watcher','Mire courtier','Salt Crow','Cinder blade','Penitent (old)','Penitent (new)']
P=Image.new('RGB',(7*200+8,2*200+30),(20,22,26));d=ImageDraw.Draw(P)
for i in range(7):
    e=Image.open('art/proposals/clan-fighters/%s_east.png'%(cl[i] if i<6 else 'ashen_penitent2')).convert('RGBA');n=Image.open('art/proposals/clan-fighters/%s_north.png'%(cl[i] if i<6 else 'ashen_penitent2')).convert('RGBA')
    for r,im in enumerate([e,n]):
        t=Image.new('RGBA',(192,192),(45,55,50,255));t.alpha_composite(im.resize((192,192),Image.NEAREST));P.paste(t.convert('RGB'),(i*200+4,26+r*200))
    d.text((i*200+6,6),names[i],font=F,fill=(231,213,179))
P.save('docs/art/boards/clan-penitent-redo.png');print(P.size)
