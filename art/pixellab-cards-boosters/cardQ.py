"""Painted cards: PixelLab drew the brush marks alone (genK.py: a sheet of four dry-brush strokes, a wave stroke, dabbed triangles, a lotus, a wash). By hand: cut them out, recolour for each style, place them (border, name stroke, window wash, ornaments). No stroke is drawn by code. python3 cardQ.py"""
import sys; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy import ndimage as ndi
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
R='art/pixellab-cards-boosters/rawC/'; O='art/handoff/card-painted/'
INK=H('090A14'); VEL=H('FFF6E0')
pal=np.unique(np.array(Image.open('art/pixellab-stats/apollo_forced.png').convert('RGB')).reshape(-1,3),axis=0).astype(int)
def snap(rgb):
    d=((rgb.astype(int)[:,None,:]-pal[None])**2).sum(2); return pal[d.argmin(1)].astype(np.uint8)
def lum(a): return 0.3*a[...,0]+0.59*a[...,1]+0.11*a[...,2]
def load(n): return np.array(Image.open(R+n+'.png').convert('RGBA'))
def recolour(s,ramp,lo=None,hi=None):
    o=s.copy(); m=o[...,3]>0; l=lum(o); lo=l[m].min() if lo is None else lo; hi=l[m].max() if hi is None else hi
    r=np.array([H(c)[:3] for c in ramp]); idx=np.clip(((l-lo)/max(1,hi-lo)*len(ramp)).astype(int),0,len(ramp)-1)
    o[m,:3]=r[idx][m]; return o
def crop(a,mask):
    ys,xs=np.where(mask); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
    c=a[y0:y1,x0:x1].copy(); c[...,3]=np.where(mask[y0:y1,x0:x1],255,0); return c
def strokes():
    a=load('K_strokes_0_s1'); m=(lum(a)<110)&(a[...,3]>0)
    lab,n=ndi.label(ndi.binary_dilation(m,iterations=2)); out=[]
    for i in range(1,n+1):
        mm=(lab==i)&m
        if mm.sum()>300: out.append(crop(a,mm))
    return out
def scale(s,f):
    im=Image.fromarray(s); w,h=max(1,round(s.shape[1]*f)),max(1,round(s.shape[0]*f)); r=np.array(im.resize((w,h),Image.LANCZOS))
    r[...,3]=np.where(r[...,3]>110,255,0); m=r[...,3]>0; r[m,:3]=snap(r[m,:3]); return r
def paste(a,s,x,y):
    h,w=s.shape[:2]
    for j in range(h):
        yy=y+j
        if not 0<=yy<a.shape[0]: continue
        for i in range(w):
            xx=x+i
            if 0<=xx<a.shape[1] and s[j,i,3]: a[yy,xx]=s[j,i]
ST=strokes()
WAVE=(lambda w:crop(w,((w[...,2].astype(int)>w[...,0].astype(int)+25)|((w[...,2].astype(int)>w[...,0].astype(int)+8)&(lum(w)>170)))&(w[...,3]>0)))(load('K_wave_0_s1'))
def main_blob(w):
    m=w[...,3]>0; m=ndi.binary_opening(m,iterations=3); lab,n=ndi.label(m); sz=ndi.sum(m,lab,range(1,n+1)); k=1+int(np.argmax(sz))
    return crop(w,ndi.binary_dilation(lab==k,iterations=3)&(w[...,3]>0))
WASH=main_blob(load('K_wash2_0_s1'))
def tri_parts(t):
    m=(lum(t)<175)&(t[...,3]>0); lab,n=ndi.label(ndi.binary_dilation(m,iterations=3)); out=[]
    for k in range(1,n+1):
        mm=(lab==k)&m
        if mm.sum()>800: out.append(crop(t,mm))
    return out
TRI=tri_parts(load('K_tonga_0_s1'))
LOTUS=(lambda l:crop(l,l[...,3]>0))(load('K_india_0_s1'))
STYLE={'ink':dict(border=['10141F','202E37','394A50'],name=['A8B5B2','C7CFCC','E7D5B3'],wash=['C7CFCC','D7B594','E7D5B3']),
 'wave':dict(border=['253A5E','3C5E8B','4F8FBA'],name=['4F8FBA','73BED3','A4DDDB'],wash=['73BED3','A4DDDB','A4DDDB']),
 'tonga':dict(border=['4D2B32','7A4841','AD7757'],name=['AD7757','C09473','D7B594'],wash=['AD7757','C09473','D7B594']),
 'india':dict(border=['253A5E','3C5E8B','4F8FBA'],name=['E7D5B3','D7B594','E7D5B3'],wash=['DF84A5','E7D5B3','E7D5B3'])}
def card(style):
    P=STYLE[style]; a=np.zeros((400,216,4),np.uint8)
    # the vellum sheet, rounded
    yy,xx=np.mgrid[0:400,0:216]; x0,y0,x1,y1,r=6,6,210,394,12
    ins=(xx>=x0)&(xx<x1)&(yy>=y0)&(yy<y1)
    for cx,cy in ((x0+r,y0+r),(x1-r-1,y0+r),(x0+r,y1-r-1),(x1-r-1,y1-r-1)):
        zone=((xx<x0+r)&(xx<cx)|(xx>x1-r-1)&(xx>cx))&((yy<y0+r)&(yy<cy)|(yy>y1-r-1)&(yy>cy))
        ins&=~(zone&(((xx-cx)**2+(yy-cy)**2)>r*r))
    a[ins]=VEL
    # the window wash: a loose wash with rough edges behind the item
    ws=scale(WASH,{'ink':0.95,'wave':1.0,'tonga':0.9,'india':0.97}[style]); ws=ws[:, ::-1] if style in ('wave','india') else ws; ws=ws[::-1] if style in ('tonga','india') else ws
    w=recolour(ws,P['wash']); paste(a,w,108-w.shape[1]//2,130-w.shape[0]//2)
    # the border: four brush strokes, overlapping at the corners, thick then thin, dry ends
    def slice_(st):
        h=st.shape[0]; c=h//2; t=st[c-11:c+11].copy()                  # a 22 px slice from the middle of the stroke, 1:1
        t=recolour(t,P['border']); m=t[...,3]>0
        core=np.zeros(t.shape[:2],bool); core[:,26:-26]=True
        for ch in range(3): t[...,ch]=np.where(core&m,ndi.median_filter(t[...,ch],size=5),t[...,ch])      # a solid core, the dry streaks stay at the two ends
        return t
    b=[slice_(s_) for s_ in ST[:4]]
    paste(a,b[0],2,-2); paste(a,b[1][::-1],2,380)                       # top, bottom
    for k,y in enumerate((4,186)): paste(a,np.rot90(b[(k+2)%4],1),-3,y)       # left, two strokes overlapping
    for k,y in enumerate((8,190)): paste(a,np.rot90(b[(k+3)%4],-1),198,y)    # right
    # the name sits on one brush stroke
    n=recolour(ST[3],P['name']); paste(a,n,108-n.shape[1]//2,255-n.shape[0]//2)
    if style=='ink':
        d=ST[2][10:25,80:96].copy(); d=recolour(d,['A53030','CF573C','CF573C']); d[0,:3,3]=0; d[0,-3:,3]=0; d[-1,:3,3]=0; d[-1,-3:,3]=0; d[0:2,0,3]=0; d[0:2,-1,3]=0; d[-2:,0,3]=0; d[-2:,-1,3]=0
        paste(a,d,186,338)      # one small red dab
    if style=='wave':
        c=scale(WAVE,0.28); paste(a,c,12,392-c.shape[0]); paste(a,c[:, ::-1],204-c.shape[1],392-c.shape[0])   # a crest curling in each bottom corner
    if style=='tonga':
        tri=[scale(t,0.3) for t in TRI]
        for k,x in enumerate(range(24,190,24)): t=tri[k%len(tri)]; paste(a,t,x,5)
        for k,x in enumerate(range(24,190,24)): t=tri[(k+1)%len(tri)][::-1]; paste(a,t,x,375)
    if style=='india':
        lo=recolour(scale(LOTUS,0.3),['202E37','A53030','CF573C','DF84A5'],lo=30,hi=230)
        for (x,y) in ((2,0),(176,0),(2,364),(176,364)): paste(a,lo,x,y)
    return a
def mock(a,name='Coutelas de bronze'):
    im=Image.fromarray(a.copy())
    sp=Image.open('/tmp/it/assets/icons/items/sword_t2.png').convert('RGBA'); sp=sp.resize((sp.width*5,sp.height*5),Image.NEAREST)
    im.alpha_composite(sp,(108-sp.width//2,130-sp.height//2))
    d=ImageDraw.Draw(im); f=ImageFont.truetype('assets/fonts/Spectral-Medium.ttf',15); f2=ImageFont.truetype('assets/fonts/Spectral-Medium.ttf',34); f3=ImageFont.truetype('assets/fonts/Spectral-Medium.ttf',13)
    w=d.textlength(name,font=f); d.text((108-w/2,247),name,font=f,fill=(9,10,20,255))
    d.text((108-d.textlength('ARME',font=f3)/2,284),'ARME',font=f3,fill=(77,43,50,255)); d.text((108-d.textlength('2',font=f2)/2,300),'2',font=f2,fill=(9,10,20,255)); d.text((108-d.textlength('ATQ',font=f3)/2,340),'ATQ',font=f3,fill=(77,43,50,255))
    return np.array(im)
if __name__=='__main__':
    import os; os.makedirs(O,exist_ok=True); out={k:card(k) for k in ('ink','wave','tonga','india')}
    for k,a in out.items(): Image.fromarray(a).save(O+f'card_{k}_common_216x400.png'); Image.fromarray(mock(a)).save(O+f'card_{k}_common_cutlass_mock_216x400.png')
    stone=(36,44,52,255); B=Image.new('RGBA',(4*440+10,820),stone)
    for i,k in enumerate(('ink','wave','tonga','india')): B.alpha_composite(Image.fromarray(mock(out[k])).resize((432,800),Image.NEAREST),(i*440+6,10))
    B.convert('RGB').save('docs/art/boards/card-painted-common.png'); C=Image.new('RGBA',(4*236+20,430),stone)
    for i,k in enumerate(('ink','wave','tonga','india')): C.alpha_composite(Image.fromarray(mock(out[k])).resize((112,207),Image.LANCZOS).resize((224,414),Image.NEAREST),(i*236+6,8))
    C.convert('RGB').save('docs/art/boards/card-painted-common-112-at-2x.png'); B.convert('RGB').crop((0,0,880,820)).save('/tmp/q1.png'); B.convert('RGB').crop((880,0,1770,820)).save('/tmp/q2.png'); C.convert('RGB').save('/tmp/q3.png')
