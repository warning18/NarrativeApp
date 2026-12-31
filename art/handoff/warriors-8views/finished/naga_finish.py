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

def bar(a,pts):
    for i,(x,y) in enumerate(pts): setp(a,x,y,H('A8B5B2') if i%4==0 else H('C7CFCC'))
def east(a):
    for y in range(22,34):
        for x in range(37,47): a[y,x]=(0,0,0,0)
    jaw(a,36,44,22)
    setp(a,45,22,INK);setp(a,45,23,INK);setp(a,44,24,INK)
    bar(a,[(43,25),(43,26),(43,27),(43,28),(42,29),(42,30),(41,31),(41,32)])      # from the chin tip, curving back
    bar(a,[(38,25),(38,26),(38,27),(38,28),(38,29),(37,30),(37,31)])               # from the corner
run('east',east)
def west(a):
    for y in range(24,34):
        for x in range(17,27): a[y,x]=(0,0,0,0)
    for x in range(19,28):
        setp(a,x,23,H('A8B5B2')); setp(a,x,24,H('95A5A4')); setp(a,x,25,INK)
    setp(a,18,23,INK);setp(a,18,24,INK);setp(a,19,25,INK)
    bar(a,[(20,26),(20,27),(20,28),(20,29),(21,30),(21,31),(22,32),(22,33)])
    bar(a,[(25,26),(25,27),(25,28),(25,29),(25,30),(26,31),(26,32)])
run('west',west)
BROWN=H('7A4841')
def wipe(a,x0,x1,y0,y1,fill=BROWN,full=True):
    PAL={H('A8B5B2'),H('C7CFCC'),H('EBEDE9'),(212,217,213),(188,193,187),(180,164,148),(106,100,99),(88,83,86),(103,56,57),(52,28,39),(80,60,59),(28,20,30),(117,92,88),(24,30,40),(58,53,59),(86,76,78)}
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            if a[y,x,3]:
                c=col(a,x,y)
                if full:
                    pale=min(c)>=128 and max(c)-min(c)<=45
                    darkred=c[0]>c[2]+25 and c[0]<115 and c[1]<70
                    hole=(c==INK and 32<=x<=40)
                    if c in PAL or pale or darkred or hole: setp(a,x,y,fill)
                else:
                    if min(c)>=170 and max(c)-min(c)<=35: setp(a,x,y,fill)
def se(a):
    wipe(a,31,42,23,30); wipe(a,31,38,31,38,full=False)
    bar(a,[(38,24),(38,25),(38,26),(38,27),(38,28),(38,29),(37,30),(37,31)])
    bar(a,[(34,24),(34,25),(34,26),(34,27),(34,28),(33,29),(33,30)])
run('south-east',se)
def sw(a):
    wipe(a,24,36,24,30); wipe(a,28,36,31,38,full=False)
    bar(a,[(26,25),(26,26),(26,27),(26,28),(26,29),(27,30),(27,31),(27,32)])
    bar(a,[(31,25),(31,26),(31,27),(31,28),(31,29),(32,30),(32,31)])
run('south-west',sw)
def fill_t(a,pts,c=H('7A4841')):
    for (x,y) in pts:
        if not a[y,x,3]: setp(a,x,y,c)
def ne(a):
    wipe(a,38,44,20,26)
    fill_t(a,[(x,y) for y in range(20,25) for x in range(37,42)])
    for y in range(20,25): setp(a,42,y,INK) if not a[y,42,3] else None
    for x in range(37,43): setp(a,x,25,INK) if not a[25,x,3] else None
    bar(a,[(41,23),(41,24),(41,25),(40,26),(40,27),(39,28),(39,29),(38,30)])
    bar(a,[(39,23),(39,24),(39,25),(39,26),(38,27),(38,28)])
run('north-east',ne)
def nw(a):
    wipe(a,18,25,21,27)
    fill_t(a,[(x,y) for y in range(21,25) for x in range(20,25)])
    for y in range(21,25): setp(a,19,y,INK) if not a[y,19,3] else None
    for x in range(19,25): setp(a,x,25,INK) if not a[25,x,3] else None
    bar(a,[(21,23),(21,24),(21,25),(22,26),(22,27),(23,28),(23,29),(24,30)])
    bar(a,[(23,23),(23,24),(23,25),(23,26),(24,27),(24,28)])
run('north-west',nw)

def north(a):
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
a=load('south'); Image.fromarray(a).save(OUT+'naga_south.png')
