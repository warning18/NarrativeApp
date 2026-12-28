"""'Better packet' versions (richer closure), gear sample, both directions, by code. A: gold ribbon + a gilded seal + gilded edge. B: a double gold cord, a gold seal at the knot, brass corner caps."""
import sys
sys.path.insert(0,'art/pixellab-cards-boosters'); sys.path.insert(0,'art/pixellab-packets')
import numpy as np, math
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
GOLD=[H(c) for c in ['884B2B','BE772B','DE9E41','E8C170','F2C14E','FFF6E0']]
INK=H('090A14')
def gild_blue(a):
    out=a.copy()
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            r,g,b,al=a[y,x]
            if al and b>r+25 and b>=g-10:
                l=(0.3*r+0.59*g+0.11*b)/255; out[y,x]=GOLD[min(5,int(l*7.5))]
    return out
def gild_ramp(a,kind):
    import draw
    ramp={tuple(c[:3]):i for i,c in enumerate(draw.RAMPS[kind])}
    out=a.copy()
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            if a[y,x,3] and tuple(a[y,x,:3]) in ramp: out[y,x]=GOLD[min(5,ramp[tuple(a[y,x,:3])]+1)]
    return out
def A_better(state,kind='gear'):
    a=np.array(Image.open(f'art/pixellab-cards-boosters/packets/A/packet_A_{kind}_{state}.png').convert('RGBA'))
    a=gild_ramp(a,kind)
    # a gilded edge: a gold line 2 px inside the paper's outline (dashed)
    from scipy import ndimage as ndi
    al=a[...,3]>0; dist=ndi.distance_transform_edt(al); y0=np.where(al.any(1))[0].min()
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            if al[y,x] and 2.5<dist[y,x]<=3.5 and y>y0+14 and (x+y)%2==0: a[y,x]=GOLD[3]
    return Image.fromarray(a)
def B_better(state,kind='gear'):
    a=np.array(Image.open(f'art/pixellab-cards-boosters/packets/B2/packet_B_{kind}_{state}.png').convert('RGBA'))
    if state!='open':
        # a double gold cord across the crimp and a gold seal at the knot
        for y in (9,10,12,13):
            for x in range(4,42):
                if a[y,x,3] and tuple(a[y,x,:3])!=(9,10,20): a[y,x]=GOLD[3] if y in (9,12) else GOLD[1]
        cx,cy=23,19
        for yy in range(cy-9,cy+10):
            for xx in range(cx-9,cx+10):
                d=math.hypot(xx-cx,yy-cy)
                if d<=8: a[yy,xx]=GOLD[1] if d>6 else (GOLD[4] if (xx+yy)<cx+cy else GOLD[2])
                if 8<d<=9: a[yy,xx]=INK
        for k in range(-3,4): a[cy+k,cx]=INK if abs(k)==3 else GOLD[5]; a[cy,cx+k]=GOLD[5] if abs(k)<3 else INK
        for k in range(-1,2): a[cy+k,cx]=INK if k else GOLD[5]
        # a gold edge stitch down both sides
        for y in range(14,a.shape[0]-6,3):
            for x in (3,42):
                if a[y,x,3]: a[y,x]=GOLD[3]
    # brass corner caps at the bottom
    h=a.shape[0]
    for (x0,fx) in ((1,1),(44,-1)):
        for k in range(10):
            for j in range(10-k):
                x=x0+fx*j; y=h-3-k
                if 0<=y<h and 0<=x<46 and a[y,x,3]: a[y,x]=GOLD[5] if j+k<2 else (GOLD[4] if j+k<6 else GOLD[2])
        for k in range(11):
            x=x0+fx*(10-k) ; y=h-3-k
            if 0<=y<h and 0<=x<46 and a[y,x,3]: a[y,x]=INK
    return Image.fromarray(a)
if __name__=='__main__':
    import os; os.makedirs('art/pixellab-cards-boosters/packets/better',exist_ok=True)
    W=Image.new('RGBA',(18*104,340),(52,60,76,255)); x=6
    for kind in ('gear','supplies','purse'):
        for dirn,fn in (('A',A_better),('B',B_better)):
            for st in ('closed','cracked','open'):
                im=fn(st,kind); im.save(f'art/pixellab-cards-boosters/packets/better/packet_{dirn}_{kind}_better_{st}.png'); W.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x,4)); x+=104
    W.convert('RGB').save('/tmp/better.png')

# ---------------------------------------------------------------- BEST (B only): the better pack + a gilded stamp + a gold crimp binding + a hanging gold wax tag (shape, not only colour)
STAMPSRC={'gear':H('E7D5B3'),'supplies':H('FFF6E0'),'purse':H('E7D5B3')}
def B_best(state,kind):
    im=B_better(state,kind); a=np.array(im.convert('RGBA')); h=a.shape[0]
    # gilded stamp: the light emblem pixels turn gold, the disc gets a gold rim
    m=(a[...,:3]==np.array(STAMPSRC[kind][:3])).all(-1)&(a[...,3]>0)
    ys,xs=np.where(m); 
    cy_disc=(58+(h-88) if state!='open' else h-30)
    for y in range(h):
        for x in range(46):
            d=math.hypot(x-23,(y-(cy_disc))*1.04)
            if m[y,x] and d<14: a[y,x]=GOLD[4]
            if 15<d<=16.5 and a[y,x,3] and (x+y)%2==0: a[y,x]=GOLD[3]
    if state!='open':
        # a gold crimp binding: a broad band on the gathered top, with a second thin band below it
        for y in (5,6,7):
            for x in range(5,41):
                if a[y,x,3] and tuple(a[y,x,:3])!=(9,10,20): a[y,x]=GOLD[4] if y==5 else (GOLD[3] if y==6 else GOLD[1])
        for x in range(5,41):
            if a[8,x,3]: a[8,x]=INK
        # a hanging wax tag: a cord from the seal and a swallow-tailed gold tag with a red wax dot
        for k in range(5): 
            if a[22+k//2,31+k,3] or True: a[22+k//2,31+k]=GOLD[3]
        tag=["kkkkkk","kYYYYk","kYrrYk","kYrrYk","kYYYYk","kYYYYk","kYkkYk","kk..kk"]
        for dy,row in enumerate(tag):
            for dx,c in enumerate(row):
                if c=='k': a[24+dy,35+dx]=INK
                elif c=='Y': a[24+dy,35+dx]=GOLD[3] if dx<3 else GOLD[2]
                elif c=='r': a[24+dy,35+dx]=H('A53030')
    return Image.fromarray(a)
if __name__=='__main__' and len(sys.argv)>1 and sys.argv[1]=='best':
    import os; os.makedirs('art/pixellab-cards-boosters/packets/best',exist_ok=True)
    W=Image.new('RGBA',(9*104,340),(52,60,76,255)); x=6
    for kind in ('gear','supplies','purse'):
        for st in ('closed','cracked','open'):
            im=B_best(st,kind); im.save(f'art/pixellab-cards-boosters/packets/best/packet_B_{kind}_best_{st}.png'); W.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x,4)); x+=104
    W.convert('RGB').save('/tmp/best.png')
