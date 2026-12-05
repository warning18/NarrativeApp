"""Ink strokes by code on the flat ink plates (0 gens): thin cracks, frost lines, veins, grain, only near the edges. python3 art/pixellab-dice/ink_strokes.py"""
import random,json,os
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16)+0 for i in (0,2,4))+(255,)
J=json.load(open('art/pixellab-dice/jobs_ink.json'))
def raw(k):return Image.open(f'art/pixellab-dice/raw/ink_{k}_{len(J[k])-1}/get_image_0.png').convert('RGBA')
INK={'flame':('752438','CF573C','090A14'),'frost':('4F8FBA','A4DDDB','151D28'),'void':('7A367B','A23E8C','090A14'),'liora':('25562E','468232','090A14')}
def walk(im,rnd,x,y,dx,dy,n,col,turn=0.35):
    for _ in range(n):
        if 4<=x<44 and 4<=y<44:im.putpixel((x,y),col)
        if rnd.random()<turn:
            if rnd.random()<.5:dx=rnd.choice([-1,0,1]) if dy else dx
            else:dy=rnd.choice([-1,0,1]) if dx else dy
        x+=dx;y+=dy
        if not(dx or dy):dx=1
def make(k,seed):
    rnd=random.Random(seed);im=raw(k) if k=='liora' else Image.open(f'art/pixellab-dice/raw/ink_{k}_{len(J[k])-1}/get_image_0.png').convert('RGBA')
    d,m,dark=[H(c) for c in INK[k]]
    if k=='liora':  # same frame as the others: add the inner grey line, clear the speckle in the middle
        for i in range(48):
            for j in range(48):
                e=min(i,j,47-i,47-j)
                if e==3:im.putpixel((i,j),H('A8B5B2'))
    for s in range(6):   # strokes start on the inner side of the frame and run inward a short way
        side=rnd.choice('NSEW');t=rnd.randint(6,41)
        x,y,dx,dy={'N':(t,5,0,1),'S':(t,42,0,-1),'W':(5,t,1,0),'E':(42,t,-1,0)}[side]
        if k=='frost':dx,dy=(dx or rnd.choice([-1,1]),dy or rnd.choice([-1,1]))
        walk(im,rnd,x,y,dx,dy,rnd.randint(5,9),m if k!='flame' else dark,.2 if k=='frost' else .4)
        if k=='flame':walk(im,rnd,x+dx,y+dy,dx,dy,rnd.randint(2,5),H('CF573C'),.2)
    if k=='void':  # faint swirl arc in one corner
        import math
        for a in range(0,150,6):
            r=11-a/30;x=int(7+r*math.cos(math.radians(a)));y=int(7+r*math.sin(math.radians(a)))
            if 4<=x<44 and 4<=y<44:im.putpixel((x,y),m)
    return im
if __name__=='__main__':
    os.makedirs('art/pixellab-dice/handoff_ink',exist_ok=True)
    for k,s in (('flame',3),('frost',4),('void',5),('liora',6)):
        make(k,s).save(f'art/pixellab-dice/handoff_ink/{k}_die_face48_ink.png')
