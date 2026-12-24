"""Hero attacks by code: the figure leans and steps, a separate weapon sprite swings on a pivot at the hand over 5 angles + a smear.
python3 art/pixellab-hero-attack/attack.py <people> <calling>   (melee: warrior sword, rogue dagger, cleric mace; cast: mage staff; shoot: ranger bow)"""
import sys,math,numpy as np
from PIL import Image
D='/tmp/mainassets/assets/visuals/heroes/doll/'
def hx(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=hx('090A14');S1=hx('C7CFCC');S2=hx('A8B5B2');S3=hx('819796');S4=hx('577277');GOLD=hx('E8C170');BR1=hx('AD7757');BR2=hx('7A4841');BR3=hx('4D2B32');CREAM=hx('FFF6E0')
# weapon sprites, pointing UP, handle bottom at (cx, bottom row); chars: .=empty
W_SWORD=["...1...","..212..","..212..","..212..","..212..","..212..","..212..","..212..","..212..","..212..","..212..","..212..","..323..","..323..","3333333",".44444.","..555..","..555..","..666.."]
W_DAGGER=["..1..","..21..","..21..","..21..","..32..","..32..","3333333","..555..","..555..","..666.."]
W_MACE=["..333..",".34443.",".44444.",".34443.","..333..","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...6..."]
W_STAFF=["..777..",".77887.",".78887.",".77887.","..777..","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...5...","...6..."]
COL={'1':S1,'2':S2,'3':S3,'4':S4,'5':BR1,'6':BR2,'7':hx('3C5E8B'),'8':hx('73BED3')}
def sprite(rows):
    w=max(len(r) for r in rows);rows=[r.center(w,'.') for r in rows];h=len(rows);im=Image.new('RGBA',(w+2,h+2),(0,0,0,0))
    for y,r in enumerate(rows):
        for x,c in enumerate(r):
            if c in COL:im.putpixel((x+1,y+1),COL[c])
    # dark outline around it
    from scipy import ndimage as ndi
    a=np.array(im)[...,3]>0;o=ndi.binary_dilation(a,structure=np.ones((3,3)))&~a
    for y,x in zip(*np.where(o)):im.putpixel((int(x),int(y)),INK)
    return im,(w+2)//2,h   # pivot: the handle's bottom centre
def rotated(spr,pivot,angle):
    """angle 0 = up, positive = clockwise (toward the front, east)."""
    C=64;cv=Image.new('RGBA',(C,C),(0,0,0,0));px,py=pivot
    cv.alpha_composite(spr,(C//2-px,C//2-py))
    return cv.rotate(-angle,resample=Image.NEAREST,center=(C//2,C//2))
def figure(people,calling):
    return np.array(Image.open(D+f'{people}_{calling}_east.png').convert('RGBA'))
def deform(src,lean,dy,step,feet):
    H,W=src.shape[:2];hip=feet-14;out=np.zeros_like(src)
    for y in range(H):
        row=src[y]
        if not (row[:,3]>0).any():continue
        if y<hip:sx=int(round(lean*(hip-y)/hip));yy=y+dy
        elif y<feet-5:sx=int(round(step*(y-hip)/9));yy=y
        else:sx=step;yy=y
        if not 0<=yy<H:continue
        r=np.roll(row,sx,axis=0);out[yy]=np.where(r[:,3:4]>0,r,out[yy])
    return out
def smear(im,pivot,a0,a1,r0,r1):
    px,py=pivot
    for k in range(60):
        a=math.radians(a0+(a1-a0)*k/59);t=k/59
        for r in range(r1-int(1+2*t),r1+1):          # a crescent: thin at its tail, 3 px at the head
            xi=int(round(px+math.sin(a)*r));yi=int(round(py-math.cos(a)*r))
            if 0<=xi<48 and 0<=yi<48:
                c=CREAM if (t>0.6 or r==r1) else (S2 if t>0.3 else S3)
                im.putpixel((xi,yi),c)
SPEC={ # (lean, dy, step, weapon angle) per frame; the contact frame has the biggest lean
 'melee':[(0,0,0,150),(-3,-1,-1,-50),(4,0,2,35),(9,1,5,90),(6,1,4,140),(1,0,1,160)],
 'cast':[(0,0,0,170),(-2,0,0,-30),(0,0,0,20),(3,0,1,80),(2,0,0,100),(0,0,0,170)],
}
def attack(people,calling):
    src=figure(people,calling);ys,xs=np.where(src[...,3]>0);feet=int(ys.max())
    kind={'warrior':'melee','rogue':'melee','cleric':'melee','mage':'cast','ranger':'cast'}[calling]
    wpn={'warrior':W_SWORD,'rogue':W_DAGGER,'cleric':W_MACE,'mage':W_STAFF}.get(calling)
    row=src[feet-15];fx=int(np.where(row[:,3]>0)[0].max())
    pivot0=(fx-1,feet-14)
    frames=[];spr=None
    if wpn:spr,px_,py_=sprite(wpn);spr_pivot=(px_,py_)
    for i,(lean,dy,step,ang) in enumerate(SPEC[kind]):
        f=deform(src,lean,dy,step,feet);im=Image.fromarray(f)
        hand=(pivot0[0]+int(round(lean*0.45)),pivot0[1]+dy-(2 if i==1 else 0))
        if i==3 and wpn:smear(im,hand,SPEC[kind][2][3]-10,ang+25,8,18)
        if wpn:
            w=rotated(spr,spr_pivot,ang);im.alpha_composite(w,(hand[0]-32,hand[1]-32))
        frames.append(im)
    return frames
def hurt(src,flip=False):
    """2 frames: thrown back 3 px with a white flash, then 2 px back with half the flash."""
    out=[]
    for back,flash in ((3,1.0),(2,0.0),):
        f=np.roll(src,-back if not flip else back,axis=1).copy()
        if flash:
            a=f[...,3]>0;f[a,:3]=(255,246,224)
        out.append(Image.fromarray(f))
    return out
if __name__=='__main__':
    people,calling=sys.argv[1],sys.argv[2]
    fr=attack(people,calling)
    S=Image.new('RGBA',(48*len(fr),48),(0,0,0,0))
    for i,f in enumerate(fr):S.alpha_composite(f,(48*i,0))
    S.save(f'art/proposals/hero-attack/{people}_{calling}_attack_east_{len(fr)}f.png')
    big=Image.new('RGBA',(48*4*len(fr),48*4),(40,50,50,255))
    for i,f in enumerate(fr):
        t=Image.new('RGBA',(48,48),(40,50,50,255));t.alpha_composite(f);big.paste(t.resize((192,192),Image.NEAREST),(i*192,0))
    big.convert('RGB').save(f'/tmp/atk_{people}_{calling}.png')
    g=[]
    for i in (0,1,2,3,4,5,0):
        t=Image.new('RGBA',(48,48),(40,50,50,255));t.alpha_composite(fr[i]);g.append(t.resize((192,192),Image.NEAREST).convert('P'))
    g[0].save(f'docs/art/boards/hero-attack-{people}-{calling}.gif',save_all=True,append_images=g[1:],duration=[160,120,90,160,120,140,300],loop=0)
