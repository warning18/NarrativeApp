# Idle layers for the three Tower giants, by code (0 gens). 180x320 layers, 4/8-frame strips are 180*N wide.
import numpy as np, json, os
from PIL import Image
S='art/handoff/tower-giants/'; O='art/handoff/tower-giants/layers/'; os.makedirs(O,exist_ok=True)
def L(n): return Image.open(S+f'tower_giant_{n}.png').convert('RGBA')
def ell(shape,cx,cy,rx,ry,feather=3):
    Y,X=np.mgrid[0:shape[0],0:shape[1]]; d=np.sqrt(((X-cx)/rx)**2+((Y-cy)/ry)**2)
    return np.clip((1-d)*min(rx,ry)/feather,0,1)
def cut(im,m):
    a=np.array(im).copy(); a[...,3]=(a[...,3]*m).astype(np.uint8); return Image.fromarray(a)
def strip(frames): 
    W=Image.new('RGBA',(180*len(frames),320),(0,0,0,0))
    for i,f in enumerate(frames): W.alpha_composite(f,(180*i,0))
    return W
def shift(im,dx,dy):
    o=Image.new('RGBA',im.size,(0,0,0,0)); o.alpha_composite(im,(dx,dy)) if dx>=0 and dy>=0 else o.paste(im,(dx,dy)); return o
meta={'canvas':'180x320, all layers full canvas, drawn at x2; base = whole plate incl. ledge, no hero'}
# ---- 10B the judge
b=L('10B'); b.save(O+'judge_base.png')
head=cut(b,ell((320,180),88,76,40,44)); head.save(O+'judge_head.png')
# chains: thin dark/grey chain on left (x<34,y20-135) and right (x>138,y0-135), plus the hand chains (x84-112,y185-262)
def box(im,x0,y0,x1,y1): m=np.zeros((320,180)); m[y0:y1,x0:x1]=1; return cut(im,m)
ch=[box(b,0,10,36,140),box(b,136,0,180,140),box(b,82,186,114,264)]
frames=[]
for dx in (0,1,0,-1):
    f=Image.new('RGBA',(180,320),(0,0,0,0))
    for c,k in zip(ch,(1,-1,1)): f.alpha_composite(shift(c,dx*k,0) if dx>=0 else shift(c,0,0).transform(c.size,Image.AFFINE,(1,0,-dx*k,0,1,0)))
    frames.append(f)
strip(frames).save(O+'judge_chains_sway_4f.png')
meta['judge']={'judge_base.png':'static plate','judge_head.png':'move 0..-1 px y, breath 1.7 s','judge_chains_sway_4f.png':'4 frames, ~3 fps ping-pong, drawn over the base; chains swing +-1 px'}
# ---- 15B lantern giant
b=L('15B'); b.save(O+'lantern_base.png'); a=np.array(b).astype(int)
head=cut(b,ell((320,180),88,56,26,40)); head.save(O+'lantern_head.png')
r,g,bl=a[...,0],a[...,1],a[...,2]
fl=(r>215)&(g>150)&(bl<190)&(r-bl>30); fm=np.zeros(fl.shape,bool); fm[25:95,60:112]=True; flame=fl&fm
lan=(r>190)&(g>110)&(bl<120)&~fm
def mk(mask,k=1.0,dy=0,extra=None):
    o=np.zeros((320,180,4),np.uint8); c=np.clip(a[...,:3]*k,0,255); o[...,:3]=c; o[...,3]=mask*255
    im=Image.fromarray(o); return shift(im,0,dy) if dy>=0 else im.transform(im.size,Image.AFFINE,(1,0,0,0,1,-dy))
rng=np.random.default_rng(5); ff=[]
for k,dy in [(1.0,0),(1.12,-1),(0.92,0),(1.2,-1),(1.0,0),(0.88,0)]:
    f=mk(flame,k,dy)
    # a couple of bright ember pixels above the flame
    p=np.array(f)
    for _ in range(3):
        x=rng.integers(80,96); y=rng.integers(26,36); p[y,x]=[255,235,150,255]
    ff.append(Image.fromarray(p))
strip(ff).save(O+'lantern_flame_6f.png')
mk(lan,1.0).save(O+'lantern_glow.png'); mk(lan,1.35).save(O+'lantern_glow_bright.png')
meta['lantern']={'lantern_base.png':'static plate','lantern_head.png':'breath 0..-1 px','lantern_flame_6f.png':'6 frames, ~9 fps random-ish loop, over the base (flame in the cage flickers)','lantern_glow.png + lantern_glow_bright.png':'lantern lights; crossfade the bright layer 0..1 slowly, each lantern the same'}
# ---- 25A banner shroud
b=L('25A'); b.save(O+'shroud_base.png')
head=cut(b,ell((320,180),88,62,34,38)); head.save(O+'shroud_head.png')
rng=np.random.default_rng(9); N=26
px=rng.integers(38,142,N); py0=rng.integers(52,100,N); sp=rng.integers(3,7,N); ph=rng.integers(0,8,N)
fr=[]
for t in range(8):
    p=np.zeros((320,180,4),np.uint8)
    for x,y0,s,h in zip(px,py0,sp,ph):
        y=y0+((t+h)%8)*s; xx=x+ (1 if (t+h)%4<2 else 0)
        if y<262:
            c=[244,250,255,255] if s>4 else [186,208,228,255]; p[y,xx]=c
            if s>5: p[y,xx+1]=c
    fr.append(Image.fromarray(p))
strip(fr).save(O+'shroud_snow_8f.png')
meta['shroud']={'shroud_base.png':'static plate','shroud_head.png':'breath 0..-1 px','shroud_snow_8f.png':'8 frames, ~8 fps loop, snow falling from the shoulders, over the base'}
json.dump(meta,open(O+'layers.json','w'),indent=1)
