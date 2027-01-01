"""The eight clan offers on a 96x96 native canvas, nothing cut by an edge; composed by hand from approved material. Output offers/<id>_{96,192,32}.png + eight_offers_sheet96.png"""
import sys,os,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
G='art/handoff/goblin-weapons/';D=G+'offers/';os.makedirs(D,exist_ok=True)
BLK=(0,0,0,255);LIGHT=(163,179,186,255);MID=(89,100,109,255);DARK=(42,45,52,255);BONE=(214,208,190,255);GOLD=(242,193,78,255);GOLD2=(190,119,43,255);GOLD3=(255,246,224,255)
GR1=(86,130,52,255);GR2=(130,170,62,255);GR3=(168,202,88,255)
def ld(p): return Image.open(p).convert('RGBA')
def cv(): return Image.new('RGBA',(96,96),(0,0,0,0))
def bbox_crop(im): return im.crop(im.getbbox())
def put(c,im,x,y): c.alpha_composite(im,(x,y))
def put_feet(c,im,cx,foot): put(c,im,cx-im.width//2,foot-im.height+1)
def slab(w,h):
    im=Image.new('RGBA',(w,h),(0,0,0,0));d=ImageDraw.Draw(im)
    d.rectangle([0,0,w-1,h-1],fill=BLK);d.rectangle([1,1,w-2,h//2],fill=LIGHT);d.rectangle([1,h//2+1,w-2,h-2],fill=MID);d.line([(1,h-2),(w-2,h-2)],fill=DARK);return im
def coin(tilt=0):
    im=Image.new('RGBA',(12,12),(0,0,0,0));d=ImageDraw.Draw(im)
    if tilt==0: d.ellipse([0,3,11,8],fill=GOLD2,outline=BLK);d.ellipse([1,4,10,6],fill=GOLD);d.point((4,5),fill=GOLD3);d.point((5,5),fill=GOLD3)
    else: d.ellipse([3,0,8,11],fill=GOLD2,outline=BLK);d.ellipse([4,1,6,10],fill=GOLD);d.point((5,3),fill=GOLD3)
    return im
head_src=np.array(ld(G+'boom_hammer_slab/slab_hand_64.png'))
beamc=[(54,63,76),(124,138,151)]
hm=(head_src[...,3]>0)
for c in beamc: hm&=~((head_src[...,:3]==c).all(2))
rust=((head_src[...,:3]==(192,114,59)).all(2)|(head_src[...,:3]==(150,71,19)).all(2)|(head_src[...,:3]==(114,44,8)).all(2))
hm&=~rust
lab,nl=ndi.label(hm,structure=np.ones((3,3)));hm&=(lab==(int(np.argmax(ndi.sum(hm,lab,range(1,nl+1))))+1))
HEAD=np.zeros_like(head_src);HEAD[hm]=head_src[hm];HEAD=Image.fromarray(HEAD);HEAD=HEAD.crop(HEAD.getbbox())
print('head',HEAD.size)
out={}
# 1. BIGGER WORKSHOP
c=cv();h5=bbox_crop(ld(G+'boom_hammer_slab/parts7_stone/boom_hammer_part_5.png'))
put(c,slab(84,10),6,85)
put(c,h5,(96-h5.width)//2,85-h5.height+1)
piece=HEAD.crop((4,4,HEAD.width-8,22));pa=np.array(piece);m=pa[...,3]>0;e=m&~ndi.binary_erosion(m,border_value=0);pa[e]=(0,0,0,255);piece=Image.fromarray(pa)
put(c,piece,34,85-h5.height-piece.height-2)          # hangs just above its place, no dots, no handle
out['bigger_workshop']=c
# 2. STEADY HANDS: two whole blocks, a small gap, one thin bone line
c=cv();H1=resample(HEAD,int(HEAD.width*0.72),int(HEAD.height*0.72));w=H1.width;gap=3
x0=(96-(2*w+gap))//2
if x0<0: x0=0
put(c,H1,x0,90-H1.height);put(c,H1,x0+w+gap,90-H1.height)
d=ImageDraw.Draw(c);d.line([(x0+w+gap//2,90-H1.height+2),(x0+w+gap//2,88)],fill=BONE)
out['steady_hands']=c
# 3. SPARE PARTS: 4 angular chunks with the hammer's facets and its orange crack, coins leaning on the heap
c=cv();ha=np.array(HEAD)
def piece_from(x0,y0,w,h):
    a=ha[y0:y0+h,x0:x0+w].copy();m=a[...,3]>0
    m2=m.copy();m2[:3,:5]=False;m2[-4:,-6:]=False
    e=m2&~ndi.binary_erosion(m2,border_value=0);a[~m2]=0;a[e]=(0,0,0,255);return Image.fromarray(a)
HW,HH=HEAD.size
p1=piece_from(0,HH-30,34,30);p2=piece_from(HW-36,HH-30,36,30);p3=piece_from(10,0,34,28);p4=piece_from(HW//2-8,HH//2-10,22,20)
put(c,p1,6,60);put(c,p2,48,62);put(c,p3,26,38);put(c,p4,56,44)
put(c,coin(1),82,74);put(c,coin(0),30,32);put(c,coin(0),42,30)
out['spare_parts']=c
# 4. HEAVIER HEAD: the whole impact frame, its ink bursts spreading left and right
imp=ld(G+'boom_hammer_slab/blow/v3_icon_impact_160x128.png');a=np.array(imp);bb=imp.getbbox();print('impact bbox',bb)
sub=imp.crop(bb)
if sub.width>96:
    s=96/sub.width;sub=resample(sub,96,max(1,int(sub.height*s)))
c=cv();put_feet(c,sub,48,91)
out['heavier_head']=c
# 5. BIGGER MAGAZINE: the whole 7-part crossbow stack with big bolts bristling out of the top
c=ld(G+'stills4/crossbow_parts7/crossbow_part_7.png');bolt=ld(G+'clips/crossbow_bolt_single.png')
def rot(im,ang):
    S=4;big=im.resize((im.width*S,im.height*S),Image.NEAREST);r=big.rotate(ang,resample=Image.NEAREST,expand=True)
    aa=np.array(resample(r,max(1,r.width//S),max(1,r.height//S)));aa[...,3]=np.where(aa[...,3]>127,255,0);return Image.fromarray(aa)
bb=c.getbbox()
for ang,(x,y) in ((80,(46,4)),(58,(52,10)),(38,(56,20)),(100,(38,2))):
    b=rot(bolt,ang);c.alpha_composite(b,(min(x,96-b.width-1),max(1,y)))
out['bigger_magazine']=c
# 6. STICKY MIXTURE: the slime comes out of the crack and runs to the ground in two uneven flows with a puddle
c=cv();bomb=bbox_crop(ld(G+'stills4/bomb_cut_64.png'));put_feet(c,bomb,48,84)
d=ImageDraw.Draw(c);bx=48-bomb.width//2;by=84-bomb.height+1
gx,gy=bx+16,by+18          # the crack
def flow(x,y,widths,ys):
    pts=[]
    for i,(w,yy) in enumerate(zip(widths,ys)):
        xx=x+int(3*np.sin(i/2.5));d.rectangle([xx,yy,xx+w,yy+1],fill=GR2);d.rectangle([xx,yy,xx+1,yy+1],fill=GR3);d.rectangle([xx+w-1,yy,xx+w,yy+1],fill=GR1)
flow(gx,gy,[5,6,5,5,6,7,6,5,5,6,6,7,6,5],[gy+2*i for i in range(14)])
flow(gx+12,gy+6,[3,3,4,3,3,4,4,3,3,4,4,5],[gy+6+2*i for i in range(12)])
d.ellipse([gx-12,80,gx+24,92],fill=GR2,outline=BLK);d.ellipse([gx-8,82,gx+18,88],fill=GR3);d.ellipse([gx-4,83,gx+8,86],fill=GR2)
out['sticky_mixture']=c
# 7. SAFETY FILTER: the whole machine, the grille in the chimney's mouth, the steam (the approved bone masses) joined to it
mach=bbox_crop(ld(G+'stills4/machine_cut_64.png'))
cv160=Image.new('RGBA',(160,128),(0,0,0,0));pos=(80-mach.width//2,116-mach.height);cv160.alpha_composite(mach,pos)
wa=np.array(cv160);ys,xs=np.where(wa[...,3]>0);top=int(ys.min());tx=int(xs[ys==top].mean())
# grille: the top four rows of the chimney become a dark plate with light stone bars
for y in range(top,top+4):
    row=np.where(wa[y,:,3]>0)[0]
    for x in row: wa[y,x]=(0,0,0,255)
    if len(row)>2:
        for x in range(row.min()+1,row.max(),2):
            if y<top+3: wa[y,x]=LIGHT
stm=np.array(ld(G+'clips/healing_machine_steam_f3.png'));silh=np.array(cv160)[...,3]>0
st=np.zeros_like(stm);mm=(stm[...,3]>0)&~ndi.binary_dilation(silh,iterations=1);st[mm]=stm[mm]
full=Image.fromarray(np.where((st[...,3]>0)[...,None],st,wa))
fb=full.getbbox();full=full.crop(fb);print('safety whole',full.size)
if full.height>90: k=90/full.height;full=resample(full,max(1,int(full.width*k)),90)
c=cv();put_feet(c,full,48,91)
out['safety_filter']=c
# 8. INK TANK: the pump's ink wave over one plain stone slab, uncut
first=np.array(ld('art/pixellab-goblin/raw/clips/pump_left128.png'))[...,3]>0;silD=ndi.binary_dilation(first,iterations=1)
raw=np.array(ld('art/pixellab-goblin/raw/clips/pump_61/f5.png'));m=(raw[...,3]>0)&~silD;m[:,:70]=False
lum=raw[...,:3].sum(2)/3;eff=np.zeros_like(raw)
for y,x in zip(*np.where(m)): eff[y,x]=BONE if lum[y,x]>170 else ((9,10,20,255) if lum[y,x]<45 else (38,44,58,255))
wv=Image.fromarray(eff);wv=wv.crop(wv.getbbox());print('wave',wv.size)
c=cv();sl=slab(70,12);put(c,sl,13,80)
if wv.height>76: s=76/wv.height;wv=resample(wv,max(1,int(wv.width*s)),76)
put(c,wv,48-wv.width//2,81-wv.height)
out['ink_tank']=c
sh=Image.new('RGBA',(8*200,260),(26,28,36,255));names=list(out)
for k,n in enumerate(names):
    im=out[n];b=im.getbbox();print(n,b)
    im.save(D+f'{n}_96.png');im.resize((192,192),Image.NEAREST).save(D+f'{n}_192.png');small=resample(im,32,32);small.save(D+f'{n}_32.png')
    cc=Image.new('RGBA',(192,192),(46,54,68,255));cc.alpha_composite(im.resize((192,192),Image.NEAREST));sh.alpha_composite(cc,(k*200+4,4))
    sh.alpha_composite(small.resize((48,48),Image.NEAREST),(k*200+76,206))
sh.save(D+'eight_offers_sheet96.png')
