"""Whole-card drafts: PixelLab bases (rawC/leather_0_s1, plate_0_s1) + code tier layer. python3 tiersC.py"""
import sys,numpy as np; sys.path.insert(0,'art/pixellab-cards-boosters')
from PIL import Image
from scipy import ndimage as ndi
import frames3 as F3
H=F3.H; INK=F3.INK; stamp=F3.stamp
def clean(p):
    a=np.array(Image.open(p).convert('RGBA')); h,w=a.shape[:2]
    # transparent outside: flood from the four corners on the light backdrop
    bg=a[0,0,:3].astype(int); d=np.abs(a[...,:3].astype(int)-bg).sum(2)<120
    lab,_=ndi.label(d); keep=np.zeros_like(d)
    for c in ((0,0),(0,w-1),(h-1,0),(h-1,w-1)):
        if d[c]: keep|=lab==lab[c]
    a[keep,3]=0
    # one more pass: pale rim pixels touching the cleared area
    near=ndi.binary_dilation(keep,iterations=2)&((a[...,:3].astype(int).sum(2)>330)&(a[...,3]>0)); a[near,3]=0
    e=np.zeros(a.shape[:2],bool); e[:6]=e[-6:]=True; e[:,:6]=e[:,-6:]=True
    a[e&(a[...,:3].astype(int).sum(2)>560)&(a[...,3]>0),3]=0
    return a
def window(a):
    dark=(a[...,:3].astype(int).sum(2)<45)&(a[...,3]>0); lab,n=ndi.label(dark)
    sz=ndi.sum(dark,lab,range(1,n+1)); k=1+int(np.argmax(sz)); ys,xs=np.where(lab==k); return xs.min(),ys.min(),xs.max(),ys.max()
PIP=["kkkk","kddk","kmmk","kmmk","kddk","kkkk"]
def pips(a,n,m,y0):
    w=4*n+2*(n-1); x0=a.shape[1]//2-w//2
    for i in range(n): stamp(a,PIP,x0+i*6,y0,{'k':INK,'d':F3.K1,'m':m})
CORN=["kkkkkkk","kLLLLhk","kLmmmmk","kLm....","kLm....","khm....","kkk...."]
def corners(a,pal):
    h,w=a.shape[:2]
    for (x,y,fx,fy) in ((0,0,0,0),(w-7,0,1,0),(0,h-7,0,1),(w-7,h-7,1,1)): stamp(a,CORN,x,y,pal,bool(fx),bool(fy))
def frame_line(a,box,c):
    x0,y0,x1,y1=box
    for x in range(x0-2,x1+3): a[y0-2,x]=c; a[y1+2,x]=c
    for y in range(y0-2,y1+3): a[y,x0-2]=c; a[y,x1+2]=c
CROWN=["....k...k...k....","...kYk.kYk.kYk...","...kYkkkYkkkYk...","..kYyYYyYYyYyYk..","..kYyyyyyyyyyYk..","..kYcyyryyycYk...".replace('...','..'),"..kkkkkkkkkkkkk.."]
def make(base,tier,n):
    a=clean(f'art/pixellab-cards-boosters/rawC/{base}_0_s1.png'); box=window(a)
    d,m,l,h=F3.ACC[tier]
    if tier!='common':
        corners(a,{'k':INK,'L':l,'h':h,'m':m})
        frame_line(a,box,m)
    pips(a,n,m,2)
    if tier=='legendary':
        big=np.zeros((a.shape[0]+7,a.shape[1],4),np.uint8); big[7:]=a
        cr=np.zeros((7,17,4),np.uint8); stamp(cr,CROWN,0,0,{'k':INK,'Y':h,'y':m,'c':H('FFF6E0'),'r':H('A53030')})
        cr=np.kron(cr,np.ones((1,1,1),np.uint8)); x=a.shape[1]//2-8; sub=big[0:7,x:x+17]; mk=cr[...,3]>0; sub[mk]=cr[mk]; a=big
    return a
if __name__=='__main__':
    import os; os.makedirs('art/pixellab-cards-boosters/cardsC',exist_ok=True)
    T=[('common',1),('rare',3),('legendary',5)]; rows=[]
    W=Image.new('RGBA',(6*236,372),(52,60,76,255)); i=0
    for b in ('leather','plate'):
        for t,n in T:
            a=make(b,t,n); Image.fromarray(a).save(f'art/pixellab-cards-boosters/cardsC/card_{b}_{t}.png')
            W.alpha_composite(Image.fromarray(a).resize((a.shape[1]*2,a.shape[0]*2),Image.NEAREST),(i*236+4,4)); i+=1
    W.convert('RGB').save('/tmp/cC.png')
