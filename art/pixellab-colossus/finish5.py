# Finishing by code (0 gens) for the generated fight-view plates.
import numpy as np, json
from PIL import Image
R='art/pixellab-colossus/raw/'; O='art/handoff/fight-view-generated/'
def load(p): return np.array(Image.open(p).convert('RGB')).astype(float)
def lum(a): return (a[...,0]*.3+a[...,1]*.59+a[...,2]*.11)/255
def ramp(l,c):
    c=np.array(c,float); l=np.clip(l,0,1)[...,None]
    return np.where(l<.5, c[0]+(c[1]-c[0])*(l/.5), c[1]+(c[2]-c[1])*((l-.5)/.5))
RED=[(48,12,20),(132,32,40),(196,78,66)]
def regrade(a,box,ramp_c,sat_max=None,mask=None):
    x0,y0,x1,y1=box; s=a[y0:y1,x0:x1]; l=lum(s)
    m=np.ones(l.shape,bool) if mask is None else mask(s)
    n=ramp(l*1.25,ramp_c); s[m]=n[m]; a[y0:y1,x0:x1]=s
def darken(a,y1,k0,k1):
    g=np.linspace(k0,k1,y1)[:,None,None]; a[:y1]*=g
def glow(a,cx,cy,r,col,al):
    Y,X=np.mgrid[0:a.shape[0],0:a.shape[1]]; d=np.hypot(X-cx,(Y-cy)*1.6)/r
    w=np.clip(1-d,0,1)[...,None]**1.5*al; a[:]=a*(1-w)+np.array(col)*w
def sc(a): return np.clip(a,0,255).astype(np.uint8)
def save(a,n): Image.fromarray(sc(a)).save(O+n)
def lowsat(s): return (s.max(-1)-s.min(-1))<60
# T1: darker top/far wall, warm lamplight, wet-stone shine, red banners
a=load(O+'T1_floors1-9.png'); a0=a.copy()
darken(a,130,.55,.92); a[130:200]*=.9
for (x,y) in [(37,115),(142,115),(13,165),(166,165)]: glow(a,x,y,26,(255,170,60),.30)
regrade(a,(50,14,66,56),RED,mask=lowsat); regrade(a,(114,14,130,56),RED,mask=lowsat)
save(a,'T1_floors1-9.png')
# T2: darker top, red carpet down the middle, red drapes
a=load(O+'T2_floors11-14.png')
darken(a,130,.5,.92); 
H,W,_=a.shape; Y,X=np.mgrid[0:H,0:W]
cx=90; half=np.interp(Y,[57,318],[16,56]); inside=(np.abs(X-cx)<half)&(Y>=60)
l=lum(a); n=ramp(l*1.3,RED); m=inside[...,None]; a=np.where(m,a*.35+n*.65,a)
for box in [(3,42,23,92),(152,64,178,122)]: regrade(a,box,RED,mask=lowsat)
save(a,'T2_floors11-14.png')
# T3: pale blue window light on the floor
a=load(O+'T3_floors16-19.png')
for (x,y,r) in [(24,205,26),(30,236,24),(156,205,26),(150,236,24),(40,270,22),(140,270,22),(60,300,20),(122,300,20)]: glow(a,x,y,r,(170,215,255),.6)
save(a,'T3_floors16-19.png')
# T4: wide terrace + red flags on towers
a=load(R+'v5_T4B_s3.png'); regrade(a,(65,68,72,98),RED,mask=lowsat); regrade(a,(102,68,110,98),RED,mask=lowsat)
save(a,'T4_floors21-29.png')
Image.open(R+'v5_T15_s3.png').convert('RGB').save(O+'T15_floor15.png')
Image.open(R+'v5_T25_s3.png').convert('RGB').save(O+'T25_floor25.png')
for k,f in [('D1','v5_D1_s3'),('D2','v5_D2_s3'),('D3','v5_D3_s4'),('D4','v5_D4_s3')]:
    Image.open(R+f+'.png').convert('RGB').save(O+f'{k}_descent.png')
