import numpy as np,sys
sys.path.insert(0,'art/pixellab-diefaces')
from PIL import Image,ImageDraw
H='art/handoff/die-faces/'
G=['power_strike','brace','fireball','bind_wounds','cleric_smite','elf_keen_eye']
def glyph(n):
    try:return Image.open(f'assets/icons/skills/{n}.png').convert('RGBA')
    except Exception:return None
def face(k,n,s=96,g=None):
    f=Image.open(f'{H}face_{k}{n}_128.png').convert('RGBA').resize((s,s),Image.NEAREST)
    if g is not None:
        gg=g.resize((s//2,s//2),Image.NEAREST);f.alpha_composite(gg,((s-s//2)//2,(s-s//2)//2))
    return f
NET={1:(1,1),2:(1,0),3:(0,1),4:(2,1),5:(1,2),6:(3,1)}
def net(k,glyphs,s=96):
    im=Image.new('RGBA',(4*s,3*s),(0,0,0,0))
    for n,(c,r) in NET.items():im.alpha_composite(face(k,n,s,glyph(G[n-1]) if glyphs else None),(c*s,r*s))
    return im
def cube(k,s=120):
    tf=face(k,1,s,glyph(G[0]));lf=face(k,2,s,glyph(G[1]));rf=face(k,3,s,glyph(G[2]))
    W=int(s*2.2);Hh=int(s*2.2);im=Image.new('RGBA',(W,Hh),(0,0,0,0));cx=W//2;top=int(s*0.15)
    a=s*0.5;b=s*0.29
    def put(f,m,dark=1.0):
        out=f.transform((W,Hh),Image.AFFINE,m,resample=Image.NEAREST)
        if dark<1:
            arr=np.array(out).astype(float);arr[...,:3]*=dark;out=Image.fromarray(arr.astype('uint8'))
        im.alpha_composite(out)
    # affine (inverse maps): output (x,y)-> input (u,v)
    def inv(o,ux,uy,vx,vy):
        det=ux*vy-uy*vx;ia,ib,ic,id_=vy/det,-vx/det,-uy/det,ux/det
        return (ia,ib,-(ia*o[0]+ib*o[1]),ic,id_,-(ic*o[0]+id_*o[1]))
    su=1/s
    # top: u->(a,b'), v->(-a,b')
    put(tf,inv((cx,top+int(s*0.58)*0),a*su*1,b*su*-1,a*su*-1,b*su*-1)) if False else None
    ox,oy=cx,top+int(2*b)
    # top face: origin at left corner of rhombus
    put(tf,inv((cx-a,top+b+0),a*su,-b*su,a*su,b*su),1.0)
    put(lf,inv((cx-a,top+b),0,a*0+s*b/ (s*0.29)*0+ (a*1.2)*su*0+ 0.0,1,0),1) if False else None
    # left face: u (right) -> (a,b); v (down) -> (0,h)
    h=s*0.6
    put(lf,inv((cx-a,top+b),a*su,b*su,0,h*su),0.75)
    put(rf,inv((cx,top+2*b),a*su,-b*su,0,h*su),0.55)
    return im
def board(k):
    s=96;n1=net(k,False,s);n2=net(k,True,s);c=cube(k,120)
    B=Image.new('RGBA',(4*s*2+40+c.width+20,3*s+16),(30,32,44,255))
    B.alpha_composite(n1,(8,8));B.alpha_composite(n2,(4*s+24,8));B.alpha_composite(c,(8*s+40,(3*s-c.height)//2+8));return B
rows=[board(k) for k in 'ABD']
W=max(r.width for r in rows);out=Image.new('RGBA',(W,sum(r.height for r in rows)),(30,32,44,255));y=0
for k,r in zip('ABD',rows):
    r.save(f'docs/art/boards/die-faces-{k}.png');out.alpha_composite(r,(0,y));y+=r.height
out.save('docs/art/boards/die-faces-full.png')
