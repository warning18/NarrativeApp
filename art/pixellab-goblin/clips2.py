"""Bomb recoloured to an Apollo poison green; machine steam by hand (bone, one flat shade, angular masses, joined to the chimney, leaning and rolling toward the hero at the lower left); pump jet by hand (lever jerk, one thick arc of ink, drops, splash)."""
import sys,os,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
D='art/handoff/goblin-weapons/clips/'
BLK=(0,0,0,255);INK=(9,10,20,255);EDGE=(89,100,109,255)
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
def weapon_on_canvas(n):
    a=Image.open(f'art/handoff/goblin-weapons/stills4/{n}_cut_64.png').convert('RGBA');bb=a.getbbox();c=a.crop(bb)
    cv=Image.new('RGBA',(160,128),(0,0,0,0));pos=(80-c.width//2,116-c.height);cv.alpha_composite(c,pos);return cv,pos,c
# ---------------- 1. BOMB: neon greens -> Apollo poison green ramp
RAMP=[(25,51,45),(37,86,46),(86,130,52),(130,170,62),(168,202,88)]
def poison(img):
    a=np.array(img).copy();r,g,b,al=[a[...,i].astype(int) for i in range(4)]
    m=(al>0)&(g>r+10)&(g>b+10)&(g>200)          # only the neon greens
    lum=(0.3*r+0.6*g+0.1*b)
    idx=np.clip(((lum-110)/(200-110)*2).astype(int)+3,3,4)
    for y,x in zip(*np.where(m)): a[y,x,:3]=RAMP[idx[y,x]]
    return Image.fromarray(a)
bomb_frames=[Image.open(f'art/handoff/goblin-weapons/clips/stink_bomb_cloud_f{i}.png').convert('RGBA') for i in range(9)]
import subprocess
bomb_frames=[poison(f) for f in bomb_frames]
gif(bomb_frames,[150,80,80,80,80,250,90,90,120],'stink_bomb_cloud',5)
# ---------------- 2. MACHINE STEAM by hand
cb,(wx,wy),wimg=weapon_on_canvas('machine')
wa=np.array(cb);ys,xs=np.where(wa[...,3]>0)
# chimney mouth: the topmost opaque pixels
top=ys.min();tx=int(xs[ys==top].mean())
BONE=(214,208,190,255)
rr=np.random.RandomState(11)
def blob(cx,cy,r,n=7,seed=0):
    r_=np.random.RandomState(seed);pts=[]
    for k in range(n):
        ang=2*np.pi*k/n+r_.uniform(-.3,.3);rad=r*r_.uniform(.7,1.15)
        pts.append((cx+np.cos(ang)*rad*1.1,cy+np.sin(ang)*rad*0.9))
    return pts
def draw_masses(c,masses,seed=0):
    im=Image.new('RGBA',(160,128),(0,0,0,0));d=ImageDraw.Draw(im)
    for i,(cx,cy,r) in enumerate(masses): d.polygon(blob(cx,cy,r,7,seed+i),fill=BONE)
    return im
def steam_frame(level):
    # level 0..: a column of angular masses joined to the chimney, leaning toward the lower left as it grows
    sizes={1:[(0,-4,5)],2:[(0,-4,6),(-4,-12,8)],3:[(0,-4,7),(-6,-14,10),(-14,-22,9)],
           4:[(0,-4,8),(-8,-14,12),(-18,-22,14),(-30,-24,11),(-40,-20,8)],      # the peak: largest, leaning and rolling down-left
           5:[(-6,-8,9),(-18,-14,12),(-30,-16,11),(-42,-12,9),(-52,-6,6)],
           6:[(-16,-6,8),(-30,-8,9),(-44,-4,7),(-54,2,5)],
           7:[(-30,-2,5),(-44,2,5)]}[level]
    return draw_masses(Image.new('RGBA',(160,128)),[(tx+dx,top+dy+4,r) for dx,dy,r in sizes],seed=level*7)
frames=[cb.copy()];durs=[150]
for lv in (1,2,3,4,5,6,7):
    c=Image.new('RGBA',(160,128),(0,0,0,0));c.alpha_composite(steam_frame(lv));c.alpha_composite(cb)   # the weapon on top: the steam is joined to the chimney
    frames.append(c);durs.append(250 if lv==4 else 90)
frames.append(cb.copy());durs.append(120)
gif(frames,durs,'healing_machine_steam',4)
# ---------------- 3. PUMP by hand: the lever jerks down, one thick arc of ink, drops, a splash
pb,(px,py),pimg=weapon_on_canvas('pump')
pa=np.array(pb);ysp,xsp=np.where(pa[...,3]>0)
# lever pieces: rows of the pump picture above the column (y<=17 in the 64 cut => py+17 on the canvas)
lever_mask=np.zeros(pa.shape[:2],bool);lever_mask[:py+14,:]=True
lever=np.zeros_like(pa);lever[lever_mask&(pa[...,3]>0)]=pa[lever_mask&(pa[...,3]>0)]
body=pa.copy();body[lever_mask]=0
lx=int(np.where(lever[...,3]>0)[1].mean());ly=int(np.where(lever[...,3]>0)[0].mean())
def rotate_lever(angle):
    S=4;im=Image.fromarray(lever).resize((160*S,128*S),Image.NEAREST)
    r=im.rotate(angle,resample=Image.NEAREST,center=(lx*S,ly*S));a=np.array(resample(r,160,128));a[...,3]=np.where(a[...,3]>127,255,0);return Image.fromarray(a)
def over_img(b,t):
    b.alpha_composite(t);return b
# nozzle tip: the rightmost opaque pixel of the lower right tube
tubes=[(y,x) for y,x in zip(ysp,xsp) if y>py+40 and pa[y,x,0]>100 and pa[y,x,1]<130]
ny,nx=max(tubes,key=lambda p:p[1])
def arc(t,th=8):
    """one thick flat black arc from the nozzle tip to the right, falling; t in 0..1 = how far it has gone"""
    im=Image.new('RGBA',(160,128),(0,0,0,0));d=ImageDraw.Draw(im)
    pts=[]
    for i in range(0,int(44*t)+1):
        x=nx+i;y=ny-int(8*np.sin(min(1,i/30)*np.pi/1.4))+int((i/44)**2*20)
        pts.append((x,y))
    for (x,y) in pts:
        w=th-(i//14)
        d.rectangle([x,y-w//2,x+1,y+w//2],fill=INK)
    return im,pts
def drops(pts,frame):
    im=Image.new('RGBA',(160,128),(0,0,0,0));d=ImageDraw.Draw(im)
    if not pts: return im
    ex,ey=pts[-1]
    for k in range(4):
        x=ex-6+k*5;y=ey+6+k*4+frame*3
        if y<114: d.rectangle([x,y,x+2,y+3],fill=INK);d.rectangle([x+1,y-2,x+1,y-1],fill=INK)
    return im
def splash(size):
    im=Image.new('RGBA',(160,128),(0,0,0,0));d=ImageDraw.Draw(im)
    cx=min(nx+40,132);cy=114
    for k in range(7):
        ox=(k-3)*int(4*size);hh=int((6-abs(k-3))*size)+3
        d.rectangle([cx+ox,cy-hh,cx+ox+int(3*size)+1,cy],fill=INK)
    d.rectangle([cx-int(18*size),cy-1,cx+int(18*size),cy+2],fill=INK)
    return im
frames=[];durs=[]
def frame(angle,t=None,dr=None,sp=None):
    c=Image.new('RGBA',(160,128),(0,0,0,0))
    if t is not None:
        a,pts=arc(t);c.alpha_composite(a)
        if dr is not None: c.alpha_composite(drops(pts,dr))
    if sp: c.alpha_composite(splash(sp))
    c.alpha_composite(Image.fromarray(body));c.alpha_composite(rotate_lever(angle));return c
frames.append(frame(0));durs.append(150)
frames.append(frame(-7));durs.append(90)                 # wind-up: the lever up
frames.append(frame(9,0.35));durs.append(70)               # jerk down, the jet starts
frames.append(frame(9,0.75,0));durs.append(70)
frames.append(frame(5,1.0,1,1.2));durs.append(250)          # IMPACT: the whole arc, drops, the splash
frames.append(frame(2,0.9,3,1.2));durs.append(90)
frames.append(frame(0,0.5,None,1.0));durs.append(90)
frames.append(frame(0,None,None,0.6));durs.append(90)
frames.append(frame(0));durs.append(120)
gif(frames,durs,'ink_pump_jet',4)
print('ok')
