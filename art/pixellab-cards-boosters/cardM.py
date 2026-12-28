"""Embellishments v2: ornaments drawn alone by PixelLab (genI.py, no init image), placed on the page by hand (cut, mirror, rotate, recolour). python3 cardM.py"""
import sys,math; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import cardK as K
H=K.H; INK=K.INK; R='art/pixellab-cards-boosters/rawC/'
def load(n,box=None):
    a=np.array(Image.open(R+n+'.png').convert('RGBA'))
    if box: x0,x1,y0,y1=box; a=a[y0:y1+1,x0:x1+1]
    return a
WAVE=load('I_wave_0_s1',(61,153,30,79)); TONGA=load('I_tonga_1_s2',(8,207,14,49)); INDIA=load('I_india_0_s1',(0,215,11,52)); KNOT=load('I_ink_1_s2',(29,92,13,114))
def paste(a,s,x,y):
    h,w=s.shape[:2]
    for j in range(h):
        for i in range(w):
            if s[j,i,3] and 0<=y+j<a.shape[0] and 0<=x+i<a.shape[1]: a[y+j,x+i]=s[j,i]
def drop24(a,cx,cy,c):
    # a teardrop 24 px tall: a point on top, a round belly (width 15)
    for y in range(24):
        t=y/23.0
        hw=int(round(7.5*math.sin(min(1,t*1.15)*math.pi/2)**1.2)) if t<0.45 else int(round(7.5*math.sqrt(max(0,1-((t-0.72)/0.28)**2)))) if t<1 else 0
        hw=max(hw,0)
        for x in range(-hw,hw+1): K.put(a,cx+x,cy+y,c)
    for y in range(5,12): K.put(a,cx-3,cy+y+4,H('FFF6E0')) if False else None
def recolour(s,ramp):
    o=s.copy(); m=o[...,3]>0; l=(0.3*o[...,0]+0.59*o[...,1]+0.11*o[...,2])
    r=[H(c) for c in ramp]
    for y,x in zip(*np.where(m)):
        o[y,x]=r[0] if l[y,x]<90 else r[1]
    return o
def small(s,h):
    # the ornament reduced to h px high (box filter, then hard alpha and the nearest palette colour), for the narrow bottom zone
    im=Image.fromarray(s); w=max(1,round(s.shape[1]*h/s.shape[0])); sm=np.array(im.resize((w,h),Image.LANCZOS))
    sm[...,3]=np.where(sm[...,3]>110,255,0); return sm
def cards():
    out={}; page=K.page
    KN=small(KNOT,40)
    def seg(strip,x0,x1,y0=None,y1=None): return strip[:, x0:x1]
    # ---------- wave ----------
    for tier in ('common','legendary'):
        a=page(); B2=H('3C5E8B')
        a[394:398,8:208]=B2; a[393,8:208]=INK
        paste(a,WAVE[:, :60] if False else WAVE,8,344) if False else None
        paste(a,WAVE,6,346)                                     # a crest rising at the bottom left
        if tier=='common': drop24(a,150,362,B2)                  # the drop, bottom, beside the crest
        else:
            side=np.rot90(WAVE,-1)[:, :34]; paste(a,side,1,262); paste(a,side,1,170); paste(a,side,1,78)   # the wave climbs the left side, cut to the frame margin
            paste(a,recolour(KN,('202E37','3C5E8B')),150,356); a[366:369,162:165]=H('F2C14E')
        out[('wave',tier)]=a
    # ---------- tonga ----------
    for tier in ('common','legendary'):
        a=page(); seg_l=TONGA[:, :84]; seg_r=TONGA[:, 116:]
        paste(a,seg_l,6,362); paste(a,seg_r,126,362)
        if tier=='common': drop24(a,108,360,H('4D2B32'))
        else:
            side=np.rot90(TONGA[:, :200],-1)[:, 6:30]
            paste(a,side,6,52); paste(a,np.rot90(TONGA[:, :200],1)[:, 6:30],186,52)
            paste(a,TONGA[:, :40],30,20); paste(a,TONGA[:, 160:],146,20)              # the top, kept clear of the pip zone
            paste(a,recolour(KN,('4D2B32','7A4841')),95,358); a[366:369,106:109]=H('F2C14E')
        out[('tonga',tier)]=a
    # ---------- india ----------
    for tier in ('common','legendary'):
        a=page(); paste(a,INDIA[:, :88],0,358); paste(a,INDIA[:, 128:],128,358)
        if tier=='common':
            drop24(a,108,360,H('202E37'))
            for k in range(8): ang=k*math.pi/4; K.put(a,round(108+16*math.cos(ang)),round(372+16*math.sin(ang)),H('A53030'))
        else:
            paste(a,np.rot90(INDIA,-1)[:, 4:34],3,52); paste(a,np.rot90(INDIA,1)[:, 4:34],183,52)
            paste(a,INDIA[:, :40],30,18); paste(a,INDIA[:, 176:],146,18)
            paste(a,recolour(KN,('202E37','3C5E8B')),95,358); a[366:369,106:109]=H('F2C14E')
        out[('india',tier)]=a
    # ---------- ink ----------
    base=np.array(Image.open(R+'H_ink_common_2_s3.png').convert('RGBA'))
    a=base.copy(); drop24(a,108,360,INK); out[('ink','common')]=a
    a=base.copy(); paste(a,KN,95,358); a[366:369,106:109]=H('F2C14E'); out[('ink','legendary')]=a
    return out
if __name__=='__main__':
    import os; O='art/handoff/card-embellishments/'; os.makedirs(O,exist_ok=True)
    c=cards(); rows=['ink','wave','tonga','india']; stone=(36,44,52,255)
    for (s,t),a in c.items(): Image.fromarray(a).save(O+f'card_{s}_{t}_216x400_v3.png')
    B=Image.new('RGBA',(2*236+2*130+30,4*420),stone)
    for r,s in enumerate(rows):
        for ci,t in enumerate(('common','legendary')):
            im=Image.fromarray(c[(s,t)]); B.alpha_composite(im,(ci*236+10,r*420+10)); B.alpha_composite(im.resize((112,207),Image.LANCZOS),(2*236+ci*130+20,r*420+10))
    B.convert('RGB').save('docs/art/boards/card-embellishments-four-styles-v3.png')
    B.convert('RGB').crop((0,0,B.width,840)).save('/tmp/m1.png'); B.convert('RGB').crop((0,840,B.width,1680)).save('/tmp/m2.png')
