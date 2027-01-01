"""The eight clan offers composed by hand from approved material (native pixels; the only scaling is one uniform majority reduction in offer 1). Output art/handoff/goblin-weapons/offers/<id>_{64,192,32}.png"""
import sys,os,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
G='art/handoff/goblin-weapons/';D=G+'offers/';os.makedirs(D,exist_ok=True)
BLK=(0,0,0,255);LIGHT=(163,179,186,255);MID=(89,100,109,255);DARK=(42,45,52,255);INK=(9,10,20,255);BONE=(214,208,190,255);GOLD=(242,193,78,255);GOLD2=(190,119,43,255);GOLD3=(255,246,224,255)
def ld(p): return Image.open(p).convert('RGBA')
def crop(im): return im.crop(im.getbbox())
def canvas(): return Image.new('RGBA',(64,64),(0,0,0,0))
def place(cv,im,x,y): cv.alpha_composite(im,(x,y))
def slab(w,h):
    im=Image.new('RGBA',(w,h),(0,0,0,0));d=ImageDraw.Draw(im)
    d.rectangle([0,0,w-1,h-1],fill=BLK);d.rectangle([1,1,w-2,h//2],fill=LIGHT);d.rectangle([1,h//2+1,w-2,h-2],fill=MID)
    d.line([(1,h-2),(w-2,h-2)],fill=DARK);return im
def coin():
    im=Image.new('RGBA',(9,6),(0,0,0,0));d=ImageDraw.Draw(im)
    d.ellipse([0,0,8,5],fill=GOLD2,outline=BLK);d.ellipse([1,1,7,3],fill=GOLD);d.point((3,2),fill=GOLD3);d.point((4,2),fill=GOLD3);return im
hp=lambda i: ld(G+f'boom_hammer_slab/parts7_stone/boom_hammer_part_{i}.png')
head=crop(Image.fromarray(np.array(ld(G+'boom_hammer_slab/parts7_stone/boom_hammer_part_3.png'))))   # reused for block pieces
out={}
# 1. BIGGER WORKSHOP: the hammer half built on a heavy slab, one more stone part hanging above its place
cv=canvas();h5=crop(hp(5));h5=resample(h5,int(h5.width*0.6),int(h5.height*0.6))      # one uniform reduction
sl=slab(60,9);place(cv,sl,2,54)
place(cv,h5,(64-h5.width)//2,54-h5.height+1)
part=crop(ld(G+'boom_hammer_slab/parts7_stone/boom_hammer_part_2.png'));part=resample(part,int(part.width*0.5),int(part.height*0.5))
place(cv,part,40,2)
d=ImageDraw.Draw(cv)
for y in range(part.height+3,part.height+9,2): d.point((40+part.width//2,y),fill=BONE)   # a dotted drop line
out['bigger_workshop']=cv
# 2. STEADY HANDS: two blocks of the hammer's head a hair apart, edges exactly aligned, one thin bone line between
cv=canvas();hh=np.array(hp(4));ys,xs=np.where(hh[...,3]>0)
H=crop(ld(G+'boom_hammer_slab/parts7_stone/boom_hammer_part_4.png'));arr=np.array(H)
# the block: the head region of the approved hammer (no beam): pieces cut from it
stone=np.array(ld(G+'stills4/../boom_hammer_slab/slab_hand_64.png'));mask=(stone[...,3]>0)&~(np.isin(stone[...,0],[54,124]))
bb=Image.fromarray(stone).getbbox();blk=Image.fromarray(stone).crop((10,6,50,52))
ba=np.array(blk);w=ba.shape[1];left=ba[:,:w//2].copy();right=ba[:,w//2:].copy()
def edge(a,side):
    a=a.copy();a[:,side]=(0,0,0,255) if True else a[:,side];return a
left=edge(left,-1);right=edge(right,0)
L=Image.fromarray(left);R=Image.fromarray(right)
place(cv,L,4,12);place(cv,R,4+L.width+3,12)
d=ImageDraw.Draw(cv);d.line([(4+L.width+1,10),(4+L.width+1,12+L.height+2)],fill=BONE)
out['steady_hands']=cv
# 3. SPARE PARTS: a heap of the backfire's stone chunks at rest, two gold coins on top
cv=canvas();rr=np.random.RandomState(4);src=np.array(ld(G+'boom_hammer_slab/slab_hand_64.png'))
def chunk(x0,y0,w,h,seed):
    blk=src[y0:y0+h,x0:x0+w].copy();m=blk[...,3]>0
    if m.sum()<40: blk=src[12:12+h,14:14+w].copy();m=blk[...,3]>0
    e=m&~ndi.binary_erosion(m,border_value=0);blk[e]=(0,0,0,255);return Image.fromarray(blk)
ch=[chunk(14,10,18,16,1),chunk(26,22,17,15,2),chunk(8,26,16,14,3),chunk(30,8,15,13,4)]
place(cv,ch[0],6,44-16+14);place(cv,ch[2],26,44-14+16);place(cv,ch[1],14,30+10);place(cv,ch[3],34,34+8)
place(cv,coin(),20,34);place(cv,coin(),31,36)
out['spare_parts']=cv
# 4. HEAVIER HEAD: the hammer's impact frame, mirrored ink bursts left and right, running out of the frame
imp=ld(G+'boom_hammer_slab/blow/v3_icon_impact_160x128.png');a=np.array(imp)
cvn=a[40:104,48:112].copy()              # native crop around the planted hammer
inkm=(cvn[...,3]>0)&(cvn[...,:3].sum(2)<80)
mid=32
ink_r=np.zeros_like(cvn);ink_r[:,mid:]=np.where(inkm[:,mid:,None],cvn[:,mid:],0)
ink_l=ink_r[:,::-1].copy();ink_l[:,mid:]=0
clear=np.zeros(inkm.shape,bool);clear[:,:mid]=inkm[:,:mid];cvn[clear]=0
mm=ink_l[...,3]>0;cvn[mm]=ink_l[mm]      # the ink bursts are mirrored so they spread two ways, the hammer is untouched
out['heavier_head']=Image.fromarray(cvn)
# 5. BIGGER MAGAZINE: a close crop of the 7-part crossbow's stack, bristling with the big bolts
cv=canvas();c7=ld(G+'stills4/crossbow_parts7/crossbow_part_7.png');bb=c7.getbbox();stk=c7.crop((bb[0],bb[1],bb[0]+58,bb[1]+50))
place(cv,stk,0,14)
bolt=ld(G+'clips/crossbow_bolt_single.png')
def rot(im,ang):
    S=4;big=im.resize((im.width*S,im.height*S),Image.NEAREST);r=big.rotate(ang,resample=Image.NEAREST,expand=True)
    a=np.array(resample(r,max(1,r.width//S),max(1,r.height//S)));a[...,3]=np.where(a[...,3]>127,255,0);return Image.fromarray(a)
for ang,(x,y) in ((80,(30,-6)),(55,(38,-2)),(35,(44,6)),(100,(22,-8))):
    b=rot(bolt,ang);place(cv,b,x,y)
out['bigger_magazine']=cv
# 6. STICKY MIXTURE: the bomb's stone cracked, thick green dripping down it
cv=canvas();bomb=crop(ld(G+'stills4/bomb_cut_64.png'));place(cv,bomb,(64-bomb.width)//2,64-bomb.height)
GR=[(86,130,52,255),(130,170,62,255),(168,202,88,255)];d=ImageDraw.Draw(cv)
for (x,y,ln) in ((22,24,18),(27,30,12),(33,26,22),(38,32,10)):
    for t in range(ln): d.rectangle([x,y+t,x+3,y+t],fill=GR[1]);d.point((x+1,y+t),fill=GR[2])
    d.ellipse([x-1,y+ln-2,x+4,y+ln+3],fill=GR[1]);d.point((x+1,y+ln),fill=GR[2])
out['sticky_mixture']=cv
# 7. SAFETY FILTER: the machine's chimney, close, a stone grille across it, the bone steam above
cv=canvas();mach=ld(G+'stills4/machine_cut_64.png');mc=mach.crop((28,0,64,44))
place(cv,mc,14,22)
d=ImageDraw.Draw(cv)
# the grille over the chimney mouth: a black plate with four light stone bars
d.rectangle([27,20,42,30],fill=BLK)
for x in (29,33,37,41-1): d.rectangle([x,21,x+1,29],fill=LIGHT)
d.rectangle([27,20,42,20],fill=MID)
steam=ld(G+'clips/healing_machine_steam_f4.png');sa=np.array(steam);bone=(sa[...,0]>190)&(sa[...,1]>185)&(sa[...,3]>0)
sb=np.zeros_like(sa);sb[bone]=sa[bone];st=Image.fromarray(sb)
if st.getbbox():
    st=st.crop(st.getbbox());place(cv,st.crop((0,0,min(st.width,64),min(st.height,19))),max(0,30-min(st.width,64)//2),0)
out['safety_filter']=cv
# 8. INK TANK: the pump's wave crescent, large, bursting over the edge of one plain stone slab
cv=canvas();first=np.array(ld('art/pixellab-goblin/raw/clips/pump_left128.png'))[...,3]>0;silD=ndi.binary_dilation(first,iterations=1)
raw=np.array(ld('art/pixellab-goblin/raw/clips/pump_61/f4.png'));m=(raw[...,3]>0)&~silD
m[:, :70]=False
lum=raw[...,:3].sum(2)/3;eff=np.zeros_like(raw)
for y,x in zip(*np.where(m)): eff[y,x]=BONE if lum[y,x]>170 else (INK if lum[y,x]<45 else (38,44,58,255))
wv=Image.fromarray(eff);wb=wv.getbbox();wv=wv.crop(wb);print('wave',wv.size)
place(cv,wv.crop((0,0,min(wv.width,60),min(wv.height,52))),2,0)
sl=slab(58,12);place(cv,sl,3,51)
out['ink_tank']=cv
bg=(46,54,68,255)
sh=Image.new('RGBA',(8*200,260),(26,28,36,255));names=list(out)
for k,n in enumerate(names):
    im=out[n];im.save(D+f'{n}_64.png');im.resize((192,192),Image.NEAREST).save(D+f'{n}_192.png');small=resample(im,32,32);small.save(D+f'{n}_32.png')
    c=Image.new('RGBA',(192,192),(46,54,68,255));c.alpha_composite(im.resize((192,192),Image.NEAREST));sh.alpha_composite(c,(k*200+4,4))
    sh.alpha_composite(small.resize((48,48),Image.NEAREST),(k*200+76,206))
sh.save(D+'eight_offers_sheet.png');print(names)
