import sys,os,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
D='art/handoff/goblin-weapons/clips/'
INK=(9,10,20,255);INK2=(38,44,58,255);BONE=(214,208,190,255)
plate=Image.open('art/handoff/brutalist/floor_galleries_vast.png').convert('RGBA');floor=plate.crop((100,350,260,478))
def gif(frames,durs,name,impact):
    g=[]
    for c in frames:
        f=floor.copy();f.alpha_composite(c);g.append(f.resize((320,256),Image.NEAREST).convert('P',palette=Image.ADAPTIVE))
    g[0].save(D+name+'.gif',save_all=True,append_images=g[1:],duration=durs,loop=0,disposal=2)
    frames[impact].save(D+name+'_impact.png')
    for i,c in enumerate(frames): c.save(D+f'{name}_f{i}.png')
    cols=5;rows=(len(frames)+cols-1)//cols;sh=Image.new('RGBA',(cols*324,rows*260),(46,54,68,255))
    for k,c in enumerate(frames):
        f=floor.copy();f.alpha_composite(c);sh.alpha_composite(f.resize((320,256),Image.NEAREST),((k%cols)*324,(k//cols)*260))
    sh.save(D+name+'_sheet.png')
src=[Image.open(f'art/pixellab-goblin/raw/clips/pump_61/f{i}.png').convert('RGBA') for i in range(9)]
first=Image.open('art/pixellab-goblin/raw/clips/pump_left128.png').convert('RGBA')
pump_sil=np.array(first)[...,3]>0;silD=ndi.binary_dilation(pump_sil,iterations=1)
OX,OY=16,-6          # the 128 clip placed on the 160x128 canvas: pump at the left, foot near the floor
def place(im):
    c=Image.new('RGBA',(160,128),(0,0,0,0));c.alpha_composite(im,(OX,OY));return c
pump160=place(first)
def effect(fr,invert=False):
    a=np.array(fr).copy();m=(a[...,3]>0)&~silD
    zone=np.zeros(m.shape,bool);zone[:ytop+22,:72]=True;m&=~zone          # the clip's own lever, left of the wave, is dropped
    o=np.zeros_like(a)
    lum=a[...,:3].sum(2)/3
    for y,x in zip(*np.where(m)):
        l=lum[y,x]
        if invert: col=INK if l>170 else (BONE if l<60 else INK2)
        else: col=BONE if l>170 else (INK if l<45 else INK2)
        o[y,x]=col
    return place(Image.fromarray(o))
# lever hand rotation for the jerk (frames 1-2), from the approved pump's own lever
pa=np.array(first);lever=np.zeros_like(pa);ys,xs=np.where(pa[...,3]>0);ytop=ys.min()
lm=np.zeros(pa.shape[:2],bool);lm[:ytop+14,:]=True
lever[lm&(pa[...,3]>0)]=pa[lm&(pa[...,3]>0)];body=pa.copy();body[lm]=0
lx=int(np.where(lever[...,3]>0)[1].mean());ly=int(np.where(lever[...,3]>0)[0].mean())
def lever_rot(angle):
    S=4;im=Image.fromarray(lever).resize((128*S,128*S),Image.NEAREST);r=im.rotate(angle,resample=Image.NEAREST,center=(lx*S,ly*S))
    a=np.array(resample(r,128,128));a[...,3]=np.where(a[...,3]>127,255,0);return Image.fromarray(a)
def pump_with(angle):
    c=Image.new('RGBA',(128,128),(0,0,0,0));c.alpha_composite(Image.fromarray(body));c.alpha_composite(lever_rot(angle));return place(c)
def frm(angle,eff=None,under=True):
    c=Image.new('RGBA',(160,128),(0,0,0,0))
    if eff is not None: c.alpha_composite(eff)
    c.alpha_composite(pump_with(angle));return c
fr=[];du=[]
def add(c,ms): fr.append(c);du.append(ms)
add(frm(0),150)
add(frm(-7),90)
e4=np.array(effect(src[4]));ys4,xs4=np.where(e4[...,3]>0);lo=np.percentile(ys4,62)
part=e4.copy();part[:int(lo)]=0
# move it down-left so it starts at the nozzle: shift so its leftmost point touches the nozzle tip
yy,xx=np.where(part[...,3]>0);part=np.roll(np.roll(part,-int(xx.min()-(OX+64)),1),0,0)
add(frm(9,Image.fromarray(part)),70)          # the ink leaves the nozzle: only the lower part of the crescent, small
add(frm(5,effect(src[4])),250)                      # IMPACT: the big black crescent of ink with its bone edge
add(frm(2,effect(src[5])),90)
add(frm(0,effect(src[6])),90)
add(frm(0,effect(src[7])),90)
add(frm(0,effect(src[8])),120)
add(frm(0),120)
gif(fr,du,'ink_pump_jet',3)
print('ok')
