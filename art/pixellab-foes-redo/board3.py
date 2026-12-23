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
D8=['west','south','east','north','south-east','north-east','north-west','south-west']
names={'ghoul':'catacomb_ghoul','pilgrim':'drowned_pilgrim','knight':'unmade_knight'}
new={}
for k,n in names.items():
    for dn in D8:
        im=sn(L(R+f'{k}_char2/Idle/rotations/{dn}.png'));save8(im,P+f'{n}_{dn}.png');new[k,dn]=im
hv={}
for dn in D8:
    im=sn(L(R+f'hound_char2/Idle/rotations/{dn}.png'));print('hound',dn,im.size,save8(im,P+f'void_hound_{dn}.png'));hv[dn]=im
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12);S=3;cell=64*S+6
plate=L('art/handoff/tower-full/plate_h1.png');hero=L('assets/visuals/hero_north/warrior.png')
def bb(im):
    a=np.array(im)[...,3];ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0];return im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
def tile(im):
    t=Image.new('RGBA',(64*S,64*S),(45,55,50,255));t.alpha_composite(im.resize((im.width*S,im.height*S),Image.NEAREST),((64-im.width)//2*S,(64-im.height)*S-2*S));return t.convert('RGB')
live={'ghoul':('Street bandit (live)','street_bandit','art/proposals/foes-south/street_bandit_south.png'),'pilgrim':('Inquisition auxiliary (live)','inquisition_soldier_03','art/proposals/foes-south/inquisition_auxiliary_south.png'),'knight':('Wreck scavenger (live)','wreck_scavenger','art/proposals/foes-south/wreck_scavenger_south.png')}
B=Image.new('RGB',(3*4*cell+8,2*cell+30+250+cell*2+40),(20,22,26));d=ImageDraw.Draw(B)
for i,k in enumerate(names):
    x0=i*4*cell;d.text((x0+6,6),names[k],font=F,fill=(231,213,179))
    prev=(L(f'art/proposals/foes-redo/prev/{names[k]}_west.png'),L(f'art/proposals/foes-redo/prev/{names[k]}_south.png'))
    old=(L(f'art/proposals/foes-six/{names[k]}_west.png'),L(f'art/proposals/foes-six/{names[k]}_south.png'))
    lw=L(f'assets/visuals/fighters/{live[k][1]}_idle_west.png');ls=L(live[k][2])
    for j,(lab,w,s) in enumerate([('12 Dec',old[0],old[1]),('redo 1',prev[0],prev[1]),('REDO 2',new[k,'west'],new[k,'south']),(live[k][0],lw,ls)]):
        d.text((x0+j*cell+6,18),lab,font=F,fill=(255,255,255));B.paste(tile(w),(x0+j*cell+4,34));B.paste(tile(s),(x0+j*cell+4,34+cell))
c=plate.copy();hb=bb(hero);c.alpha_composite(hb,(40-hb.width//2,301-hb.height))
for k,x in zip(names,[84,126,168]):
    fb=bb(new[k,'south']);c.alpha_composite(fb,(x-fb.width//2,301-fb.height))
y=34+2*cell+6;B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB'),(6,y))
d.text((380,y+4),'game size x2: party from behind, ghoul, pilgrim, knight',font=F,fill=(231,213,179))
y2=y+240;d.text((6,y2),'Void hound: its 8 views from the approved front picture (south, west, east, north, and the four diagonals), x3',font=F,fill=(231,213,179))
for j,dn in enumerate(['south','west','east','north','south-east','north-east','north-west','south-west']):
    B.paste(tile(hv[dn]).resize((cell*2//3,cell*2//3),Image.NEAREST),(j*(cell*2//3+6)+4,y2+18))
B=B.crop((0,0,B.width,y2+18+cell*2//3+8));B.save('docs/art/boards/foe-redo-three-hound-views.png');print(B.size)
