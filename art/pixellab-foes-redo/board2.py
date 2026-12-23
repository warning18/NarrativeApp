import sys;sys.path.insert(0,'/tmp')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from apollo_remap import remap
R='art/pixellab-foes-redo/raw/';P='art/proposals/foes-redo/'
L=lambda p:Image.open(p).convert('RGBA')
def sn(im):
    x=np.array(im.convert('RGBA'));r=np.array(remap(im.convert('RGBA'),pal='apollo+cores'));r[...,3]=np.where(x[...,3]>=128,255,0);r[r[...,3]==0,:3]=0;return Image.fromarray(r)
def save8(im,p):
    a=np.array(im);op=a[...,3]>0;cols,inv=np.unique(a[...,:3][op],axis=0,return_inverse=True)
    q=np.zeros(a.shape[:2],np.uint8);q[op]=inv.reshape(-1)+1;o=Image.new('P',im.size);pl=[0,0,0]+cols.flatten().tolist();o.putpalette(pl+[0]*(768-len(pl)));o.putdata(q.flatten().tolist());o.save(p,transparency=0);return len(cols)
names={'ghoul':'catacomb_ghoul','pilgrim':'drowned_pilgrim','reflection':'hollow_reflection','knight':'unmade_knight'}
base={'ghoul':('Street bandit (base)','street_bandit','art/proposals/foes-south/street_bandit_south.png'),'pilgrim':('Inquisition auxiliary (base)','inquisition_soldier_03','art/proposals/foes-south/inquisition_auxiliary_south.png'),'reflection':('White soldier (base)','white_soldier','art/proposals/foes-south/white_soldier_south.png'),'knight':('Wreck scavenger (base)','wreck_scavenger','art/proposals/foes-south/wreck_scavenger_south.png')}
new={}
for k,n in names.items():
    for dn in ['west','south','east','north','south-east','north-east','north-west','south-west']:
        im=sn(L(R+f'{k}_char/Idle/rotations/{dn}.png'));c=save8(im,P+f'{n}_{dn}.png')
        if dn in('west','south'):new[k,dn]=im
hd=sn(L(R+'hound_7.png'));print('hound',save8(hd,P+'void_hound_south.png'));hd2=sn(L(R+'hound_8.png'));save8(hd2,P+'void_hound_south_alt.png')
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12);S=3;cell=64*S+6
plate=L('art/handoff/tower-full/plate_h1.png');hero=L('assets/visuals/hero_north/warrior.png')
def bb(im):
    a=np.array(im)[...,3];ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0];return im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
def tile(im):
    t=Image.new('RGBA',(64*S,64*S),(45,55,50,255));t.alpha_composite(im.resize((im.width*S,im.height*S),Image.NEAREST),((64-im.width)//2*S,(64-im.height)*S-2*S));return t.convert('RGB')
# board: per foe row: old v1 | NEW | live base | west above/south below
B=Image.new('RGB',(4*(3*cell)+8,2*cell+30+245),(20,22,26));d=ImageDraw.Draw(B)
for i,k in enumerate(names):
    x0=i*3*cell;d.text((x0+6,6),names[k],font=F,fill=(231,213,179))
    olds=(L(f'art/proposals/foes-six/{names[k]}_west.png'),L(f'art/proposals/foes-six/{names[k]}_south.png'))
    bw=L(f'assets/visuals/fighters/{base[k][1]}_idle_west.png');bs=L(base[k][2])
    for j,(lab,w,s) in enumerate([('v1',olds[0],olds[1]),('NEW',new[k,'west'],new[k,'south']),(base[k][0],bw,bs)]):
        d.text((x0+j*cell+6,18),lab,font=F,fill=(255,255,255))
        B.paste(tile(w),(x0+j*cell+4,34));B.paste(tile(s),(x0+j*cell+4,34+cell))
c=plate.copy();hb=bb(hero);c.alpha_composite(hb,(40-hb.width//2,301-hb.height))
for k,x in zip(names,[78,108,138,168]):
    fb=bb(new[k,'south']);c.alpha_composite(fb,(x-fb.width//2,301-fb.height))
B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB'),(6,34+2*cell+6))
d.text((380,34+2*cell+10),'game size x2: party from behind, then the four new foes (ghoul, pilgrim, reflection, knight)',font=F,fill=(231,213,179))
B.save('docs/art/boards/foe-redo-four.png');print(B.size)
# hound board
h=[('Void hound v2 (NEW)',hd),('alt (no init)',hd2),('Void hound v1',sn(L(R+'hound_2.png'))),('Plague hound (live)',L('assets/visuals/boss_south/plague_hound.png')),('Inquisition soldier',L('art/proposals/foes-south/inquisition_soldier_south.png'))]
B=Image.new('RGB',(len(h)*cell+8,cell+30+245),(20,22,26));d=ImageDraw.Draw(B)
for i,(n,im) in enumerate(h):d.text((i*cell+6,6),n,font=F,fill=(231,213,179));B.paste(tile(im),(i*cell+4,26))
c=plate.copy();c.alpha_composite(hb,(60-hb.width//2,301-hb.height))
for im,x in [(hd,100),(h[4][1],142)]:
    fb=bb(im);c.alpha_composite(fb,(x-fb.width//2,301-fb.height))
B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB'),(6,26+cell+6))
d.text((380,26+cell+10),'game size x2: party from behind, void hound v2, Inquisition soldier',font=F,fill=(231,213,179))
B.save('docs/art/boards/void-hound-front-2.png');print(B.size)
