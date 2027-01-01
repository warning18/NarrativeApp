"""Machine steam from the bomb cloud's masses (mirrored, sheared, re-timed, bone shades with a faint green light); pump ink as big as the cloud (high thick arc, two ink shades, a tall crown splash)."""
import sys,os,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
D='art/handoff/goblin-weapons/clips/'
BLK=(0,0,0,255);INK=(9,10,20,255);INK2=(38,44,58,255);EDGE=(89,100,109,255)
BONE_L=(226,220,200,255);BONE_M=(196,190,172,255);BONE_D=(150,148,138,255);GLOW=(198,222,168,255)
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
    cv=Image.new('RGBA',(160,128),(0,0,0,0));pos=(80-c.width//2,116-c.height);cv.alpha_composite(c,pos);return cv,pos
def cloud_layer(i):
    a=np.array(Image.open(f'art/pixellab-goblin/raw/clips/bomb_51/f{i}.png').convert('RGBA'))
    r,g,b,al=[a[...,k].astype(int) for k in range(4)];m=(al>0)&(g>r+10)&(g>b+10);lum=0.3*r+0.6*g+0.1*b
    full=np.zeros((128,160),bool);full[:,16:144]=m;l=np.zeros((128,160));l[:,16:144]=lum;return full,l
# ---------------- MACHINE
cb,(wx,wy)=weapon_on_canvas('machine');wa=np.array(cb);ys,xs=np.where(wa[...,3]>0);top=int(ys.min());tx=int(xs[ys==top].mean())
def steam(i,sink=0,grow=1.0,glow=True):
    m,l=cloud_layer(i);out=np.zeros((128,160,4),np.uint8)
    if not m.any(): return out
    lo,hi=np.percentile(l[m],8),np.percentile(l[m],92)
    for y,x in zip(*np.where(m)):
        dx=x-80;dy=116-y                                  # height above the foot of the source cloud
        nx=int(round(tx-dx*0.9*grow-dy*0.55*grow));ny=int(round(top+6-dy*0.85*grow+sink))   # mirrored, sheared to the lower left, sinking later
        t=(l[y,x]-lo)/max(1,hi-lo)
        col=GLOW if (glow and t>0.86) else (BONE_L if t>0.55 else (BONE_M if t>0.25 else BONE_D))
        for oy in (0,1):
            for ox in (0,1):
                yy,xx=ny+oy,nx+ox
                if 0<=yy<128 and 0<=xx<160: out[yy,xx]=col
    return out
def over(b,t):
    o=b.copy();m=t[...,3]>0;o[m]=t[m];return o
frames=[cb.copy()];durs=[150]
seq=[(1,0,0.55),(2,0,0.7),(3,0,0.85),(5,0,1.0),(6,6,1.0),(7,14,0.95),(8,22,0.8)]      # different order from the bomb; the peak is the 4th entry
for k,(i,sink,grow) in enumerate(seq):
    s=steam(i,sink,grow);c=Image.fromarray(over(np.array(cb) if False else s,np.array(cb)) if False else s)
    fr=Image.new('RGBA',(160,128),(0,0,0,0));fr.alpha_composite(c);fr.alpha_composite(cb);frames.append(fr);durs.append(250 if k==3 else 90)
frames.append(cb.copy());durs.append(120)
gif(frames,durs,'healing_machine_steam',4)
# ---------------- PUMP
pb,(px,py)=weapon_on_canvas('pump');pa=np.array(pb);ysp,xsp=np.where(pa[...,3]>0)
lever_mask=np.zeros(pa.shape[:2],bool);lever_mask[:py+14,:]=True
lever=np.zeros_like(pa);lever[lever_mask&(pa[...,3]>0)]=pa[lever_mask&(pa[...,3]>0)];body=pa.copy();body[lever_mask]=0
lx=int(np.where(lever[...,3]>0)[1].mean());ly=int(np.where(lever[...,3]>0)[0].mean())
def rotate_lever(angle):
    S=4;im=Image.fromarray(lever).resize((160*S,128*S),Image.NEAREST);r=im.rotate(angle,resample=Image.NEAREST,center=(lx*S,ly*S))
    a=np.array(resample(r,160,128));a[...,3]=np.where(a[...,3]>127,255,0);return Image.fromarray(a)
tubes=[(y,x) for y,x in zip(ysp,xsp) if y>py+40 and pa[y,x,0]>100 and pa[y,x,1]<130];ny,nx=max(tubes,key=lambda p:p[1])
IX,IY=148,112          # impact point on the floor
def arc_pts(t):
    pts=[];n=int(90*t)
    for i in range(n+1):
        u=i/90.0;x=nx+(IX-nx)*u;y=ny+(IY-ny)*u-np.sin(np.pi*u)*58     # a high arc: the peak near y=30
        pts.append((x,y))
    return pts
def draw_arc(t):
    im=Image.new('RGBA',(160,128),(0,0,0,0));d=ImageDraw.Draw(im);pts=arc_pts(t);n=len(pts)
    for i,(x,y) in enumerate(pts):
        w=int(14-6*i/max(1,n));
        d.ellipse([x-w/2,y-w/2,x+w/2,y+w/2],fill=INK)
        d.ellipse([x-w/2+1,y-w/2-1,x+w/4,y],fill=INK2)       # the second, lighter ink shade on the upper edge: volume
    return im
def drops(t,f):
    im=Image.new('RGBA',(160,128),(0,0,0,0));d=ImageDraw.Draw(im)
    pts=arc_pts(t)
    if len(pts)<30: return im
    ex,ey=pts[-1]
    for k in range(4):
        x=ex-12+k*7;y=ey-6+k*9+f*8
        if y<108: d.rectangle([x,y,x+3,y+5],fill=INK);d.rectangle([x+1,y-3,x+2,y-1],fill=INK);d.rectangle([x,y,x+1,y+2],fill=INK2)
    return im
def crown(h,spread=1.0,w=1.0):
    """a splash crown: tapering pillars leaning outward from the centre, round heads, loose drops, a wavy puddle"""
    im=Image.new('RGBA',(160,128),(0,0,0,0));d=ImageDraw.Draw(im)
    heights=[.42,.7,.92,1.0,.86,.62,.4]
    for k,hh in enumerate(heights):
        kk=k-3;hp=int(hh*h);bx=IX+kk*int(6*spread);tx_=bx+kk*int(3*spread*hh)     # leaning out
        d.polygon([(bx-4,IY),(bx+4,IY),(tx_+2,IY-hp),(tx_-2,IY-hp)],fill=INK)
        d.ellipse([tx_-4,IY-hp-4,tx_+4,IY-hp+4],fill=INK)
        d.line([(bx-3,IY),(tx_-2,IY-hp)],fill=INK2,width=1)
        if hh>0.85: d.ellipse([tx_-2+kk*2,IY-hp-13,tx_+2+kk*2,IY-hp-8],fill=INK)
    pw=int(24*spread*w)
    d.rectangle([IX-pw,IY-2,IX+pw,IY+3],fill=INK)
    for q in range(-pw,pw,6): d.ellipse([IX+q,IY-5,IX+q+6,IY+1],fill=INK)
    return im
def frame(angle,t=None,dr=None,cr=None):
    c=Image.new('RGBA',(160,128),(0,0,0,0))
    if cr: c.alpha_composite(crown(*cr))
    if t is not None: c.alpha_composite(draw_arc(t))
    if dr is not None and t is not None: c.alpha_composite(drops(t,dr))
    c.alpha_composite(Image.fromarray(body));c.alpha_composite(rotate_lever(angle));return c
fr=[];du=[]
def add(c,ms): fr.append(c);du.append(ms)
add(frame(0),150);add(frame(-8),90);add(frame(10,0.35),60);add(frame(10,0.75),60)
add(frame(5,1.0,0,(42,1.0,1.0)),250)         # IMPACT: the full arc and a tall crown
add(frame(2,0.85,1,(50,1.2,1.2)),90);add(frame(0,0.45,2,(30,1.3,1.3)),90);add(frame(0,None,None,(14,1.2,1.4)),90);add(frame(0),120)
gif(fr,du,'ink_pump_jet',4)
print('ok')
