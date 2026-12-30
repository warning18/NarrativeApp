"""Ink stroke v4: from the FIRST PixelLab stroke (a real brush mark): violet -> black/dark grey, the dry torn end kept and lengthened, sheared ~13 degrees (column by column shift, lossless), cream light on the lower edge only and in the gaps of the dry end, splashes = solid black dots with one cream pixel below. ~120x44."""
import numpy as np, os
from PIL import Image
from scipy import ndimage as ndi
R='art/pixellab-newskills/raw/'; O='art/handoff/new-skills/'
CREAM=(231,213,179,255); BLK=(13,17,26,255); DG=(32,46,55,255)
src=np.array(Image.open(R+'ink_stroke_1/get_image_0.png').convert('RGBA')); H0,W0=src.shape[:2]
al=src[...,3]>0
# recolour: violet/purple -> black, dark violet shadows -> dark grey
rgb=src[...,:3].astype(int)
violet=al&(rgb[...,0]>rgb[...,1]+20)&(rgb[...,2]>rgb[...,1]+15)
src[violet,:3]=BLK[:3]
src[al&(rgb.sum(2)>200)&~violet,:3]=DG[:3]
# drop the old splashes: keep the biggest component plus pieces touching it
lab,n=ndi.label(al,structure=np.ones((3,3))); big=1+int(np.argmax(ndi.sum(al,lab,range(1,n+1))))
keep=lab==big; src[~keep]=0
# lengthen the dry torn end: repeat the last 20 columns' structure fading, 14 columns more
tail=src[:,-20:].copy(); ext=[]
for k in range(14):
    col=tail[:,k%20].copy(); a=col[:,3]>0
    # thin it more and more
    drop=np.array([((y*7+k*13)%10)<(2+k*0.45) for y in range(H0)])
    col[a&drop]=0; ext.append(col)
body=np.concatenate([src]+[e[:,None] for e in ext],1); W1=body.shape[1]
# shear ~13 degrees rising to the right
slope=0.23; Wc=min(W1,120); body=body[:,:W1]
Hc=44; out=np.zeros((Hc,W1,4),np.uint8)
for x in range(W1):
    dy=int(round((W1-1-x)*slope))           # columns on the left sit lower
    top=Hc-H0-2-int(round((W1-1)*slope))+dy+0
    for y in range(H0):
        yy=top+y
        if 0<=yy<Hc: out[yy,x]=body[y,x]
# fit to 120 wide: crop empty columns
cols=np.nonzero((out[...,3]>0).any(0))[0]; out=out[:,cols.min():cols.min()+min(W1-cols.min(),120)]
if out.shape[1]<120: out=np.pad(out,((0,0),(0,120-out.shape[1]),(0,0)))
# cream light: lower edge only
a=out[...,3]>0; below=np.zeros_like(a); below[:-1]=a[1:]
lower=(~a)&np.roll(a,1,axis=0); lower[0]=False
for y,x in zip(*np.nonzero(lower)):
    h=((x*73856093)^(y*19349663))%100
    if h<75: out[y,x]=CREAM
# cream gaps in the dry end: transparent pixels enclosed above and below by ink, x>78
for x in range(78,out.shape[1]):
    for y in range(1,Hc-1):
        if not a[y,x] and a[y-1,x] and a[y+1,x]: out[y,x]=CREAM
# splashes: solid black dots with ONE cream pixel below
for (x,y) in ((113,4),(117,12),(108,2),(101,7),(118,21),(4,33),(12,40),(95,3),(86,6)):
    if x<120 and y<Hc-1 and out[y,x,3]==0:
        out[y,x]=BLK
        if x+1<120: out[y,x+1]=BLK
        if y+1<Hc and out[y+1,x,3]==0: out[y+1,x]=CREAM
Image.fromarray(out).save(O+'ink_of_death/ink_stroke.png')
S=5
for nm,bg in (('dark',(24,22,32,255)),('cream',(255,246,224,255))):
    im=Image.fromarray(out).resize((out.shape[1]*S,out.shape[0]*S),Image.NEAREST); b=Image.new('RGBA',im.size,bg); b.alpha_composite(im); b.convert('RGB').save(O+f'ink_of_death/ink_stroke_x5_on_{nm}.png')
print(out.shape)
