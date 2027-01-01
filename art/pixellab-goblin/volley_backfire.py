import sys,os,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
D='art/handoff/goblin-weapons/clips/'
BLK=(0,0,0,255);LIGHT=(163,179,186,255);MID=(89,100,109,255);DARK=(42,45,52,255);INK=(9,10,20,255);EDGE=(89,100,109,255);FL=(255,246,224,255)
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
    cv=Image.new('RGBA',(160,128),(0,0,0,0));cv.alpha_composite(c,(80-c.width//2,116-c.height));return cv,(80-c.width//2,116-c.height,c.size)
# ---------------- crossbow volley by hand: four bolts leave the groove in turn, the crossbow recoils and clanks
cb,(x0,y0,sz)=weapon_on_canvas('crossbow')
def bolt_img():
    im=Image.new('RGBA',(34,11),(0,0,0,0));d=ImageDraw.Draw(im)
    d.rectangle([0,3,22,3],fill=BLK);d.rectangle([0,4,22,5],fill=LIGHT);d.rectangle([0,6,22,7],fill=MID);d.rectangle([0,8,22,8],fill=BLK)
    d.rectangle([0,4,4,7],fill=DARK)
    d.polygon([(23,1),(33,5),(23,9)],fill=LIGHT,outline=BLK);d.polygon([(25,3),(30,5),(25,7)],fill=MID)
    return im
B=bolt_img()
# groove front in canvas coordinates (64-space (52,36) and (50,44) of the cut picture)
def pos(k,t): return (x0+(46 if k%2==0 else 44)+int(t*22),y0+(30 if k%2==0 else 38)-2+int(t*10))
frames=[];durs=[]
def add(c,ms): frames.append(c);durs.append(ms)
add(cb.copy(),150)
launch=[1,2,3,4]      # frame index at which each bolt leaves
for f in range(1,9):
    c=Image.new('RGBA',(160,128),(0,0,0,0))
    rec=-2 if f in (1,2) else (-1 if f in (3,4) else 0)
    jit=1 if f%2==0 else 0
    w=Image.new('RGBA',(160,128),(0,0,0,0));w.alpha_composite(cb,(rec,jit));c.alpha_composite(w)
    for k,lf in enumerate(launch):
        if f>=lf:
            t=f-lf;px,py=pos(k,t)
            px+=t*0;
            for tr in range(1,4):       # a dry ink streak behind the bolt
                tx=px-tr*9;ty=py-int(tr*4)
                ImageDraw.Draw(c).line([(tx,ty+4),(tx+8,ty+6)],fill=(INK if tr<3 else EDGE),width=2)
            if px<126 and py<117: c.alpha_composite(B,(px,py))
    add(c,70 if f<7 else 110)
impact=4
gif(frames,durs,'auto_crossbow_volley',impact)
# ---------------- shared backfire, three sizes: the weapon bulges, a flat white flash, then soot and chunks; effect only (weapon silhouette used for the flash)
still=np.array(resample(Image.open('art/pixellab-goblin/raw/impact_ground_41.png').convert('RGBA'),99,79))
def splat_layers():
    lum=still[...,:3].sum(2);op=still[...,3]>0
    ink=np.zeros_like(still);ink[op&(lum<120)&(np.arange(79)[:,None]>50)]=still[op&(lum<120)&(np.arange(79)[:,None]>50)]
    lab,nl=ndi.label(op,structure=np.ones((3,3)));chips=np.zeros_like(still)
    for l in range(1,nl+1):
        m=lab==l
        if m.sum()<40 and np.where(m)[0].mean()<40: chips[m]=still[m]
    return ink,chips
INKL,CHIPL=splat_layers()
def to_canvas(layer,sx,sy,cx,cy):
    """scale a layer horizontally by sx and vertically by sy (inverse nearest), centred on (cx, foot cy)"""
    h,w=layer.shape[:2];W2=int(w*sx);H2=int(h*sy);out=np.zeros((128,160,4),np.uint8)
    for y in range(H2):
        for x in range(W2):
            p=layer[min(h-1,int(y/sy)),min(w-1,int(x/sx))]
            if p[3]:
                yy=cy-H2+y;xx=cx-W2//2+x
                if 0<=yy<128 and 0<=xx<160: out[yy,xx]=p
    return out
def over(b,t):
    o=b.copy();m=t[...,3]>0;o[m]=t[m];return o
def backfire(size,name):
    k={'small':(1.0,1.0,8,6),'medium':(1.5,1.4,14,12),'large':(2.1,1.9,22,20)}[size]
    sx,sy,nchip,dil=k
    w=np.array(cb)
    sil=(w[...,3]>0)
    frames=[];durs=[]
    cx,cy=80,116
    base=cb
    frames.append(base.copy());durs.append(150)
    # bulge: the weapon stretched 8% wider and 6% taller, nearest
    bul=np.zeros_like(w)
    ys,xs=np.where(sil)
    for y,x in zip(ys,xs):
        nx=int(round(cx+(x-cx)*1.08));ny=int(round(cy+(y-cy)*1.06))
        if 0<=nx<160 and 0<=ny<128: bul[ny,nx]=w[y,x]
    frames.append(Image.fromarray(bul));durs.append(120)
    # flat white flash over the weapon grown by dil px
    big=ndi.binary_dilation(sil,iterations=dil);fl=np.zeros_like(w);fl[big]=FL;frames.append(Image.fromarray(fl));durs.append(50)
    ink=to_canvas(INKL,sx*1.3,sy*0.9,cx,cy+2);chip=to_canvas(CHIPL,sx*1.1,sy*1.1,cx,cy-8)
    # chunks of the weapon flying: its own pixels, 3x3 blocks, thrown out
    rr=np.random.RandomState(5);chunks=np.zeros_like(w)
    blocks=[(bx,by) for by in range(0,128,8) for bx in range(0,160,8) if sil[by:by+8,bx:bx+8].sum()>20]
    rr.shuffle(blocks)
    def throw(t):
        o=np.zeros_like(w)
        for (bx,by) in blocks[:max(5,nchip)]:
            ang=np.arctan2(by-(cy-20),bx-cx)+rr.uniform(-0.4,0.4)
            d=t*sx*rr.uniform(8,16);nx=int(bx+np.cos(ang)*d);ny=int(by+np.sin(ang)*d*0.8+(t*t*3 if t>2 else 0))
            if 0<=nx<150 and 0<=ny<118: o[ny:ny+8,nx:nx+8]=w[by:by+8,bx:bx+8]
        return o
    for t in (1,2,3):
        f=over(over(ink if t>1 else np.zeros_like(w),throw(t)),np.zeros_like(w));f=over(f,chip if t<3 else np.zeros_like(w))
        frames.append(Image.fromarray(f));durs.append(90 if t<3 else 250)
    # eaten away from the edges
    cur=over(ink,throw(3));m=cur[...,3]>0;dist=ndi.distance_transform_edt(np.pad(m,1))[1:-1,1:-1];nz=rr.rand(128,160)*3
    for thr in (3,7,12,99):
        f=cur.copy();f[(dist+nz)<thr]=0 if thr<90 else 0
        frames.append(Image.fromarray(f));durs.append(90)
    gif(frames,durs,name,4)
for s in ('small','medium','large'): backfire(s,f'backfire_{s}')
print('done')
