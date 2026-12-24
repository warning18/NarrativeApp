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

def sp(im,xy,c):
    if 0<=xy[0]<im.width and 0<=xy[1]<im.height:im.putpixel(xy,c)
def ranger(people):
    """Bow held out in front, string drawn, release, the arrow flies (frames 3-4 carry it; arrow.png is the same arrow for the stage)."""
    src=figure(people,'ranger');ys,xs=np.where(src[...,3]>0);feet=int(ys.max())
    row=src[feet-20];fx=int(np.where(row[:,3]>0)[0].max());hx_,hy_=fx+1,feet-20
    spec=[(0,0,0),(0,0,1),(-1,0,2),(-2,0,5),(1,0,0),(0,0,0)]   # lean, ., pull; frame 3 = full draw, 4 = release
    frames=[]
    for i,(lean,_,pull) in enumerate([(0,0,0),(-1,0,1),(-2,0,3),(-3,0,5),(1,0,0),(0,0,0)]):
        f=deform(src,lean,0,0,feet);im=Image.fromarray(f)
        bx=hx_+4+(0 if i<5 else -1);cy=hy_ if i>0 else hy_+2
        h=10 if i>0 else 8                          # the bow, raised for the draw
        for k in range(-h,h+1):
            x=bx+int(round(3*math.cos(k/h*math.pi/2)))-3+ (0)
            xx=bx+3-int(round(4*(1-abs(k)/h)**0.8))*0 + int(round(3*(1-(k/h)**2)))
            for dx,c in ((0,BR2),(1,BR1)):
                px_=bx+int(round(3*(1-(k/h)**2)))+dx
                if 0<=px_<48 and 0<=cy+k<48:sp(im,(px_,cy+k),c)
            ox=bx+int(round(3*(1-(k/h)**2)))-1
            if 0<=ox<48 and 0<=cy+k<48:sp(im,(ox,cy+k),INK)
        tipx=bx;strx=bx-pull       # the string from tip to tip, pulled back in the middle
        for k in range(-h,h+1):
            sx=int(round(tipx-pull*(1-abs(k)/h)))
            if 0<=sx<48 and 0<=cy+k<48:sp(im,(sx,cy+k),S2)
        if i in (1,2,3):                              # the nocked arrow
            for x in range(strx,strx+13):
                if 0<=x<48:im.putpixel((x,cy),BR1 if x<strx+9 else S1)
            sp(im,(min(47,strx+13),cy),S1);sp(im,(strx,cy-1),CREAM);sp(im,(strx,cy+1),CREAM)
        if i==4:                                       # released: the arrow in flight, leaving the frame
            for x in range(bx+14,min(48,bx+27)):im.putpixel((x,cy),BR1 if x<bx+22 else S1)
            for x in range(bx+8,bx+13):sp(im,(x,cy),S3)      # speed trail
        frames.append(im)
    return frames
def arrow_sprite():
    im=Image.new('RGBA',(16,5),(0,0,0,0))
    for x in range(3,12):im.putpixel((x,2),BR1)
    for x in range(12,15):im.putpixel((x,2),S1)
    im.putpixel((15,2),S1);im.putpixel((11,1),S1);im.putpixel((11,3),S1)
    for (x,y) in ((2,1),(2,3),(3,1),(3,3)):im.putpixel((x,y),CREAM)
    return im
if __name__=='__main__' and len(sys.argv)>2 and sys.argv[2]=='ranger':
    fr=ranger(sys.argv[1])
    S=Image.new('RGBA',(48*len(fr),48),(0,0,0,0))
    for i,f in enumerate(fr):S.alpha_composite(f,(48*i,0))
    S.save(f'art/proposals/hero-attack/{sys.argv[1]}_ranger_attack_east_6f.png');arrow_sprite().save('art/proposals/hero-attack/arrow.png')
    big=Image.new('RGBA',(48*4*len(fr),192),(40,50,50,255))
    for i,f in enumerate(fr):
        t=Image.new('RGBA',(48,48),(40,50,50,255));t.alpha_composite(f);big.paste(t.resize((192,192),Image.NEAREST),(i*192,0))
    big.convert('RGB').save('/tmp/atk_ranger.png')
    g=[]
    for i in (0,1,2,3,4,5,0):
        t=Image.new('RGBA',(48,48),(40,50,50,255));t.alpha_composite(fr[i]);g.append(t.resize((192,192),Image.NEAREST).convert('P'))
    g[0].save(f'docs/art/boards/hero-attack-{sys.argv[1]}-ranger.gif',save_all=True,append_images=g[1:],duration=[160,140,140,200,140,300,300],loop=0)
