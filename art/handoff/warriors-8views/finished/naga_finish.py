from PIL import Image
import numpy as np, os
D='/home/user/NarrativeApp/art/handoff/warriors-8views/naga/'
OUT='/tmp/tr/naga8/'; os.makedirs(OUT,exist_ok=True)
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
INK=H('090A14'); PALES={H('A8B5B2'),H('C7CFCC'),H('EBEDE9')}
def load(n): return np.array(Image.open(D+f'naga_{n}.png').convert('RGBA'))
def col(a,x,y): return tuple(int(v) for v in a[y,x,:3]) if a[y,x,3] else None
def setp(a,x,y,c):
    if 0<=x<64 and 0<=y<64: a[y,x]=(*c,255)
def clear(a,x0,x1,y0,y1,pales_only=True):
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            if a[y,x,3] and (col(a,x,y) in PALES or not pales_only): a[y,x]=(0,0,0,0)
def barbel(a,pts):
    for i,(x,y) in enumerate(pts): setp(a,x,y,H('C7CFCC') if i%3==0 else H('A8B5B2'))
def close_mouth(a,x0,x1,y,d=1):
    # lower lip row of muzzle colour and a dark mouth line above it
    for x in range(min(x0,x1),max(x0,x1)+1):
        if not a[y,x,3] or col(a,x,y)==INK or col(a,x,y) in PALES: setp(a,x,y,H('819796'))
        setp(a,x,y+1,INK) if not a[y+1,x,3] else None
def run(n,fn):
    a=load(n); fn(a); Image.fromarray(a).save(OUT+f'naga_{n}.png')

def jaw(a,x0,x1,ytop,ink_row=True):
    """close the mouth: muzzle row, jaw row, ink below"""
    for x in range(x0,x1+1):
        setp(a,x,ytop,H('A8B5B2')); setp(a,x,ytop+1,H('95A5A4'))
        if ink_row: setp(a,x,ytop+2,INK)
def east(a):
    clear(a,36,47,22,31,pales_only=False) if False else None
    for y in range(22,32):
        for x in range(37,47):
            a[y,x]=(0,0,0,0)
    jaw(a,36,44,22)
    setp(a,45,22,INK);setp(a,45,23,INK);setp(a,44,24,INK)
    barbel(a,[(39,25),(39,26),(40,27),(40,28),(39,29),(39,30)])
    barbel(a,[(42,25),(42,26),(42,27),(43,28),(43,29)])
    barbel(a,[(37,25),(37,26),(37,27),(37,28)])
run('east',east)

def west(a):
    for y in range(24,31):
        for x in range(17,27): a[y,x]=(0,0,0,0)
    for x in range(19,28):
        setp(a,x,23,H('A8B5B2')); setp(a,x,24,H('95A5A4')); setp(a,x,25,INK)
    setp(a,18,23,INK);setp(a,18,24,INK);setp(a,19,25,INK)
    barbel(a,[(26,26),(26,27),(25,28),(25,29),(26,30),(26,31)])
    barbel(a,[(23,26),(23,27),(23,28),(22,29),(22,30)])
    barbel(a,[(21,26),(21,27),(21,28),(21,29)])
run('west',west)
def north(a):
    # tan highlights of the pouch -> leather; spine and crossed straps
    tans={H('AD7757'),H('C09473'),H('D7B594'),(216,160,120),(181,135,104),(192,148,115),(196,161,132)}
    for y in range(26,44):
        for x in range(20,41):
            if a[y,x,3] and col(a,x,y) in tans: setp(a,x,y,H('7A4841'))
    for y in range(28,43):
        setp(a,31,y,H('341C27')); setp(a,32,y,H('341C27'))
    for i in range(0,13):
        for (x0,y0,dx) in ((24,29,1),(38,29,-1)):
            x=x0+dx*i; y=y0+i
            if 0<=x<64 and a[y,x,3]:
                setp(a,x,y,H('4D2B32'))
                if a[y,x+1,3] and col(a,x+1,y) not in (INK,): setp(a,x+1,y,H('AD7757'))
    for x in range(24,39):
        if a[28,x,3] and col(a,x,28)!=INK: setp(a,x,28,H('4D2B32'))
run('north',north)
for n in ['south','south-east','south-west','north-east','north-west']:
    a=load(n); Image.fromarray(a).save(OUT+f'naga_{n}.png')
