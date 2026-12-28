"""Four embellishment styles, common and legendary: ink = PixelLab's dry-brush page (H_ink_common_2_s3) plus brush strokes by hand; wave, tonga, india by hand (cardK.py). Board with four rows. python3 cardL.py"""
import sys,math; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import cardK as K
H=K.H; INK=K.INK
def brush(a,pts,w0,w1,c,seed=1,dry=0.18):
    from scipy.interpolate import splprep,splev
    arr=np.array(pts,float); tck,_=splprep([arr[:,0],arr[:,1]],s=0,k=min(3,len(pts)-1)); u=np.linspace(0,1,max(60,len(pts)*14)); xs,ys=splev(u,tck); pts=list(zip(xs,ys))
    rng=np.random.default_rng(seed); n=len(pts)
    for i in range(n-1):
        (x0,y0),(x1,y1)=pts[i],pts[i+1]; L=int(max(abs(x1-x0),abs(y1-y0),1))
        for s in range(L+1):
            t=(i+s/L)/(n-1); w=w0+(w1-w0)*t
            x=x0+(x1-x0)*s/L; y=y0+(y1-y0)*s/L
            for dx in range(-int(w),int(w)+1):
                for dy in range(-int(w),int(w)+1):
                    if dx*dx+dy*dy<=w*w+0.5 and (rng.random()>dry*(0.4+t) or w<1.2): K.put(a,round(x+dx),round(y+dy),c)
def base():
    return np.array(Image.open('art/pixellab-cards-boosters/rawC/H_ink_common_2_s3.png').convert('RGBA'))
def ink_common():
    a=base()
    # the first ink: one drop and a faint ripple, near the top
    K.drop(a,108,30,INK)
    for k in range(0,360,12):
        t=math.radians(k); K.put(a,round(108+12*math.cos(t)),round(46+3*math.sin(t)),H('A8B5B2'))
    return a
def ink_legendary():
    a=base()
    # a long dry brush line down the left side that loops into a knot, its cut end loose
    pts=[(18,372),(22,300),(16,240),(24,180),(34,130),(52,96),(70,70),(60,52),(44,62),(48,86),(70,96),(92,78),(96,56),(80,50)]
    brush(a,pts,2.6,1.2,INK,seed=3)
    pts2=[(80,50),(70,60),(66,76),(72,100)]; brush(a,pts2,1.2,0.6,INK,seed=4)   # the loose cut end
    # the dry-brush edge heavier on the right and bottom, a few strokes
    brush(a,[(204,40),(206,140),(203,260),(206,360)],2.4,1.4,INK,seed=5)
    brush(a,[(30,392),(90,394),(150,391),(200,393)],2.0,1.0,INK,seed=6)
    # a thin gold line through the knot only
    from scipy.interpolate import splprep,splev
    kp=np.array([(70,70),(60,52),(44,62),(48,86),(70,96),(92,78),(96,56)],float); tck,_=splprep([kp[:,0],kp[:,1]],s=0,k=3); xs,ys=splev(np.linspace(0,1,80),tck); K.curve(a,[(round(x),round(y)) for x,y in zip(xs,ys)],H('F2C14E'),1)
    return a
if __name__=='__main__':
    import os; O='art/handoff/card-embellishments/'; os.makedirs(O,exist_ok=True)
    cards={('ink','common'):ink_common(),('ink','legendary'):ink_legendary(),('wave','common'):K.wave_card('common'),('wave','legendary'):K.wave_card('legendary'),('tonga','common'):K.tonga_card('common'),('tonga','legendary'):K.tonga_card('legendary'),('india','common'):K.india_card('common'),('india','legendary'):K.india_card('legendary')}
    for (s,t),a in cards.items(): Image.fromarray(a).save(O+f'card_{s}_{t}_216x400.png')
    stone=(36,44,52,255)
    rows=['ink','wave','tonga','india']
    B=Image.new('RGBA',(2*236+2*130+30,4*420),stone)
    for r,s in enumerate(rows):
        for c,t in enumerate(('common','legendary')):
            im=Image.fromarray(cards[(s,t)])
            B.alpha_composite(im,(c*236+10,r*420+10))
            B.alpha_composite(im.resize((112,207),Image.LANCZOS),(2*236+c*130+20,r*420+10))
    B.convert('RGB').save('docs/art/boards/card-embellishments-four-styles.png')
    B.convert('RGB').crop((0,0,B.width,840)).save('/tmp/emb1.png'); B.convert('RGB').crop((0,840,B.width,1680)).save('/tmp/emb2.png')
