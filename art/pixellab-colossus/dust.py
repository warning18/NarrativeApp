"""Dust puffs for the giants' blows, by code (0 gens). 6 frames of 128x56 in a strip (768x56); impact point at the bottom centre (64,48)."""
import random,math
from PIL import Image
def hx(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
PAL={'titan':[hx('D0DA91') if False else hx('E1EBD9'),hx('AFC2AF'),hx('83988E'),hx('5D766F')],   # light .. shade: the Titan's pale mist
     'statue':[hx('DA9E7A'),hx('B3624F'),hx('7E4040'),hx('4A2830')]}                                # warm sand, as the Tower's
FW,FH=128,56
def frame(kind,t,seed=1):
    pal=PAL[kind];rnd=random.Random(seed);im=Image.new('RGBA',(FW,FH),(0,0,0,0));px=im.load()
    n=20;spread=8+t*9;rise=t*2.5
    blobs=[]
    for i in range(n):
        side=-1 if i%2==0 else 1;k=((i//2)+1)/(n//2)
        ang=k*math.pi*0.5
        x=64+side*(spread*(0.35+0.65*k))*(0.8+0.4*rnd.random())
        y=FH-8-rise-(math.sin(ang)*(5+t*2.4)*(1-k*0.5))*(0.6+0.8*rnd.random())
        r=(5+5.5*(1-k)+rnd.random()*2.5)*(1.0+0.07*t) if t<4 else (4+4*(1-k)+rnd.random()*2)
        blobs.append((x,y,r))
    for j in range(3):blobs.append((64+rnd.randrange(-4,5),FH-10-rise-j*3-t*1.5,max(3,9-t*1.2)))
    # thin out in the last frames
    if t>=4:blobs=[bb for i,bb in enumerate(blobs) if i%(t-2)!=1]
    for (x,y,r) in sorted(blobs,key=lambda q:-q[1]):
        for yy in range(int(y-r-1),int(y+r+2)):
            for xx in range(int(x-r-1),int(x+r+2)):
                if not(0<=xx<FW and 0<=yy<FH):continue
                d=math.hypot(xx-x,(yy-y)*1.2)
                if d<=r:
                    sdw=(xx-x)*0.7+(yy-y)*0.7
                    c=pal[0] if sdw<-r*0.3 else (pal[1] if sdw<r*0.3 else pal[2])
                    if d>r-1.3 and sdw>r*0.1:c=pal[2] if t>=3 else pal[3]
                    px[xx,yy]=c
    return im
def strip(kind,n=6):
    S=Image.new('RGBA',(FW*n,FH),(0,0,0,0))
    for t in range(n):S.alpha_composite(frame(kind,t,seed=3),(FW*t,0))
    return S
if __name__=='__main__':
    for k in ('titan','statue'):
        s=strip(k);s.save(f'art/handoff/colossus/fx/dust_{k}_6f.png')
        bg=Image.new('RGBA',s.size,(40,50,50,255));bg.alpha_composite(s);bg.resize((s.width*2,s.height*2),Image.NEAREST).save(f'/tmp/dust_{k}.png')
