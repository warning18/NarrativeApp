import sys;sys.path.insert(0,'/tmp')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from apollo_remap import remap
R='art/pixellab-foes-redo/raw/'
def sn(im):
    x=np.array(im.convert('RGBA'));r=np.array(remap(im.convert('RGBA'),pal='apollo+cores'));r[...,3]=np.where(x[...,3]>=128,255,0);r[r[...,3]==0,:3]=0;return Image.fromarray(r)
def save8(im,p):
    a=np.array(im);op=a[...,3]>0;cols,inv=np.unique(a[...,:3][op],axis=0,return_inverse=True)
    q=np.zeros(a.shape[:2],np.uint8);q[op]=inv.reshape(-1)+1;o=Image.new('P',im.size);pl=[0,0,0]+cols.flatten().tolist();o.putpalette(pl+[0]*(768-len(pl)));o.putdata(q.flatten().tolist());o.save(p,transparency=0);return len(cols)
L=lambda p:Image.open(p).convert('RGBA')
import os;os.makedirs('art/proposals/foes-redo',exist_ok=True)
sw=sn(L(R+'sexton_char/Idle/rotations/west.png'));ss=sn(L(R+'sexton_char/Idle/rotations/south.png'))
print('sexton',save8(sw,'art/proposals/foes-redo/bone_sexton_west.png'),save8(ss,'art/proposals/foes-redo/bone_sexton_south.png'))
for dn in ['east','north','south-east','north-east','north-west','south-west']:save8(sn(L(R+f'sexton_char/Idle/rotations/{dn}.png')),f'art/proposals/foes-redo/bone_sexton_{dn}.png')
hd=sn(L(R+'hound_2.png'));print('hound',save8(hd,'art/proposals/foes-redo/void_hound_south.png'))
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12)
plate=L('art/handoff/tower-full/plate_h1.png');hero=L('assets/visuals/hero_north/warrior.png')
def bb(im):
    a=np.array(im)[...,3];ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0];return im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
ex=[('Inquisition soldier','inquisition_soldier_02','art/proposals/foes-south/inquisition_soldier_south.png'),('Street bandit','street_bandit','art/proposals/foes-south/street_bandit_south.png'),('Harbour rat','rat','art/proposals/foes-south/harbor_rat_south.png'),('White soldier','white_soldier','art/proposals/foes-south/white_soldier_south.png')]
def exw(n):return L(f'assets/visuals/fighters/{n}_idle_west.png')
S=3;cell=64*S+6
# board 1: sexton
cols=[('Bone sexton v1 (old)',L('art/proposals/foes-six/bone_sexton_west.png'),L('art/proposals/foes-six/bone_sexton_south.png')),('Bone sexton NEW',sw,ss)]+[(n,exw(w),L(s)) for n,w,s in ex]
B=Image.new('RGB',(len(cols)*cell+8,2*cell+30+250),(20,22,26));d=ImageDraw.Draw(B)
for i,(n,w,s) in enumerate(cols):
    d.text((i*cell+6,6),n,font=F,fill=(231,213,179))
    for r,im in enumerate([w,s]):
        t=Image.new('RGBA',(64*S,64*S),(45,55,50,255));o=((64-im.width)//2*S,(64-im.height)*S-2*S);t.alpha_composite(im.resize((im.width*S,im.height*S),Image.NEAREST),(o[0],o[1]));B.paste(t.convert('RGB'),(i*cell+4,26+r*cell))
c=plate.copy();hb=bb(hero);c.alpha_composite(hb,(60-hb.width//2,301-hb.height))
xs=[100,140]
for (n,w,s),x in zip(cols[1:3],xs):
    fb=bb(s);c.alpha_composite(fb,(x-fb.width//2,301-fb.height))
B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB'),(6,26+2*cell+6))
d.text((380,26+2*cell+10),'game size x2: party from behind, new sexton, Inquisition soldier',font=F,fill=(231,213,179))
B.save('docs/art/boards/foe-redo-sexton.png');print(B.size)
# board 2: hound
h=[('Void hound (front, NEW)',hd),('Plague hound (live)',L('assets/visuals/boss_south/plague_hound.png')),('Harbour rat',L('art/proposals/foes-south/harbor_rat_south.png')),('Inquisition soldier',L('art/proposals/foes-south/inquisition_soldier_south.png')),('Street bandit',L('art/proposals/foes-south/street_bandit_south.png'))]
B=Image.new('RGB',(len(h)*cell+8,cell+30+250),(20,22,26));d=ImageDraw.Draw(B)
for i,(n,im) in enumerate(h):
    d.text((i*cell+6,6),n,font=F,fill=(231,213,179));t=Image.new('RGBA',(64*S,64*S),(45,55,50,255));t.alpha_composite(im.resize((im.width*S,im.height*S),Image.NEAREST),((64-im.width)//2*S,(64-im.height)*S-2*S));B.paste(t.convert('RGB'),(i*cell+4,26))
c=plate.copy();c.alpha_composite(hb,(60-hb.width//2,301-hb.height))
for im,x in [(hd,100),(h[3][1],142)]:
    fb=bb(im);c.alpha_composite(fb,(x-fb.width//2,301-fb.height))
B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB'),(6,26+cell+6))
d.text((380,26+cell+10),'game size x2: party from behind, void hound, Inquisition soldier',font=F,fill=(231,213,179))
B.save('docs/art/boards/void-hound-front.png');print(B.size)
