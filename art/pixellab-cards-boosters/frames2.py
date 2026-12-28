"""Card frames v2 (Manager's notes): WARM metals that sit with the ink and parchment pages, rarity in the SILHOUETTE at arm's length:
A (one family, refined): common = dark warm iron band with a parchment inner line, notched corners; rare = bronze band + big round corner bosses with a gem + a top and bottom medallion;
legendary = gold band + crown corners + a tall crest at the top and the bottom + side finials.
B (bolder iron + leather): common = iron and leather, cut corners, no studs; rare = bronze studs (8), square corner plates; legendary = gold inlay, 20 studs, five-tooth crown (one broken).
104x172, transparent centre, 11 px border, thicker bottom. By code (the hero ornaments are then polished by PixelLab, see polish.py). python3 frames2.py"""
import numpy as np
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=H('090A14'); K0=H('341C27'); K1=H('4D2B32'); K2=H('7A4841'); K3=H('AD7757'); K4=H('C09473'); K5=H('D7B594'); K6=H('E7D5B3')
Z0=H('602C2C'); Z1=H('884B2B'); Z2=H('BE772B'); Z3=H('DE9E41'); Z4=H('E8C170'); Z5=H('F2C14E'); CR=H('FFF6E0')
G1=H('394A50'); G2=H('577277'); G3=H('819796'); B1=H('4F8FBA'); B2=H('73BED3'); B3=H('A4DDDB'); RD=H('A53030'); RD2=H('CF573C')
T=(0,0,0,0); Wd,Hd=104,172
def blank(): return np.zeros((Hd,Wd,4),np.uint8)
def put(a,x,y,c):
    if 0<=x<Wd and 0<=y<Hd: a[y,x]=c
def stamp(a,rows,x0,y0,pal,fx=False,fy=False):
    rows=rows[::-1] if fy else rows
    for dy,row in enumerate(rows):
        row=row[::-1] if fx else row
        for dx,ch in enumerate(row):
            if ch in pal: put(a,x0+dx,y0+dy,pal[ch])
def ringfill(a,k,c_tl,c_br):
    x0,y0,x1,y1=k,k,Wd-1-k,Hd-1-k
    a[y0,x0:x1+1]=c_tl; a[y0:y1+1,x0]=c_tl; a[y1,x0:x1+1]=c_br; a[y0:y1+1,x1]=c_br
def ink(a,k):
    x0,y0,x1,y1=k,k,Wd-1-k,Hd-1-k
    a[y0,x0:x1+1]=INK; a[y1,x0:x1+1]=INK; a[y0:y1+1,x0]=INK; a[y0:y1+1,x1]=INK
def band(a,tones):
    """tones: list of (tl,br) from the outside in, each 1 px; ink outside and inside"""
    ink(a,0)
    for i,(tl,br) in enumerate(tones): ringfill(a,1+i,tl,br)
    n=1+len(tones); ink(a,n)
    a[n+1:Hd-n-1,n+1:Wd-n-1]=T
    return n
def shelf(a,n,tl,mid,br):
    for y,c in ((Hd-n-4,INK),(Hd-n-3,tl),(Hd-n-2,mid),(Hd-n-1,br)): a[y,n+1:Wd-n-1]=c
# ------------------------------------------------------------------------------ ornaments (hand-pixelled strings)
GOLD={'k':INK,'a':Z2,'b':Z3,'c':Z4,'d':Z5,'e':CR,'r':RD,'s':RD2,'g':B2,'h':B1}
BRZ={'k':INK,'a':Z0,'b':Z1,'c':Z2,'d':Z3,'e':Z4,'r':RD,'s':RD2,'g':B2,'h':B1}
CROWN_CORNER=["k.k..k.k...","kdkkkdkk...","kcdkdcdk...","kbcdcdbk...","kabcddbk...","kkabbbak...","..kkkkkk..."]
BOSS=["..kkkkkk...","kkbcddcbkk.","kbcddeedcbk","kcdeghgedck","kcdeghgedck","kbcddeedcbk","kkbcddcbkk.","..kkkkkk..."]   # a round corner boss with a gem
MEDAL=[".....kkkkk.....","...kkcddddck...",".kkcddeeeddckk.","kbcdeeghgeedcbk",".kkcddeeeddckk.","...kkcddddck...",".....kkkkk....."]
CREST=["..........k..........",".........kdk.........","....k...kdedk...k....","...kdk.kcdedck.kdk...","..kcdkkbcdddcbkkdck..",".kbcdcbbcddecbbcdcbk.","kabcddcbbcddcbbcddcak","kkabbbcaabbbbaacbbbak",".kkkkkkkkkkkkkkkkkkk."]
FINIAL=[".kk.","kddk","kcek","kbdk","kabk",".kk."]
def crest33():
    rows=[]
    W_=33
    peaks=[(4,5),(10,7),(16,10),(22,7),(28,5)]   # (x, height)
    grid=[['.']*W_ for _ in range(11)]
    for px_,h in peaks:
        for k in range(h):
            y=10-3-k
            w=max(0,(h-k)//3)
            for dx in range(-w,w+1):
                if 0<=px_+dx<W_ and 0<=y<11: grid[y][px_+dx]='d' if k<h-1 else 'e'
            for dx in (-w-1,w+1):
                if 0<=px_+dx<W_ and 0<=y<11 and grid[y][px_+dx]=='.': grid[y][px_+dx]='k'
        if 0<=10-3-h<11: grid[10-3-h][px_]='k'
    for y in range(8,11):
        for x in range(0,W_):
            grid[y][x]='k' if y in(8,10) else ('c' if x%6 else 'b')
    for x in (4,10,16,22,28): grid[9][x]='r' if x==16 else 'g'
    grid[3][16]='e'
    return [''.join(r) for r in grid]
CREST33=crest33()
def medal25():
    W_=25; g=[['.']*W_ for _ in range(11)]
    for y in range(11):
        half=int(12*(1-abs(y-5)/5.6))
        for x in range(12-half,12+half+1):
            g[y][x]='k' if (x in (12-half,12+half) or y in (0,10)) else ('d' if y<5 else 'c')
    for dx in (-4,0,4): g[5][12+dx]='g' if dx else 'h'
    g[4][12]='e'
    return [''.join(r) for r in g]
MEDAL25=medal25()
# ------------------------------------------------------------------------------ A
def frameA(r):
    a=blank()
    if r=='common':
        n=band(a,[(K2,K1),(K3,K2),(K2,K1),(K1,K0),(K5,K3),(K1,K0)])   # dark warm iron, a parchment line inside
        shelf(a,n,K4,K3,K1)
        for (x0,y0) in ((0,0),(Wd-3,0),(0,Hd-3),(Wd-3,Hd-3)): a[y0:y0+3,x0:x0+3]=T
        for x in (28,52,76): a[0,x]=T; a[Hd-1,x]=T
        for y in (43,86,129): a[y,0]=T; a[y,Wd-1]=T
    if r=='rare':
        n=band(a,[(Z3,Z1),(Z2,Z1),(Z2,Z0),(Z1,Z0),(Z4,Z2),(Z1,Z0)])
        shelf(a,n,Z4,Z3,Z1)
        for (x0,y0,fx,fy) in ((0,0,False,False),(Wd-11,0,True,False),(0,Hd-8,False,True),(Wd-11,Hd-8,True,True)): stamp(a,BOSS,x0,y0 if not fy else y0-0,BRZ,fx,fy)
        stamp(a,MEDAL25,40,0,BRZ); stamp(a,MEDAL25,40,Hd-11,BRZ,False,True)
        for y in (60,112): stamp(a,[".kk.","kdek","kcbk",".kk."],0,y,BRZ); stamp(a,[".kk.","kdek","kcbk",".kk."],Wd-4,y,BRZ,True)
    if r=='legendary':
        n=band(a,[(Z5,Z2),(Z4,Z2),(Z4,Z3),(Z3,Z2),(CR,Z4),(Z2,Z1)])
        shelf(a,n,CR,Z4,Z2)
        for (x0,y0,fx,fy) in ((0,0,False,False),(Wd-11,0,True,False),(0,Hd-7,False,True),(Wd-11,Hd-7,True,True)): stamp(a,CROWN_CORNER,x0,y0,GOLD,fx,fy)
        stamp(a,CREST33,36,0,GOLD); stamp(a,CREST33,36,Hd-11,GOLD,False,True)
        for y in (46,86,126): stamp(a,FINIAL,0,y,GOLD); stamp(a,FINIAL,Wd-4,y,GOLD,True)
    return a
# ------------------------------------------------------------------------------ B
def frameB(r):
    a=blank(); gold=(r=='legendary'); bronze=(r=='rare')
    ink(a,0)
    iron=[(G3,G1),(G2,G1),(G2,G1),(G1,INK)] if False else [(K3,K1),(K2,K1),(K2,K0),(K1,K0)]
    for i,(tl,br) in enumerate(iron): ringfill(a,1+i,tl,br)
    ink(a,5)
    lea=[(Z4,Z2),(Z3,Z2),(Z3,Z1),(Z2,Z1)] if gold else ([(K5,K3),(K4,K2),(K3,K2),(K2,K1)] if not bronze else [(Z4,Z2),(Z3,Z1),(Z2,Z1),(Z1,Z0)])
    for i,(tl,br) in enumerate(lea): ringfill(a,6+i,tl,br)
    ink(a,10); a[11:Hd-11,11:Wd-11]=T
    for y,c in ((Hd-15,INK),(Hd-14,K4 if not gold else Z4),(Hd-13,K3 if not gold else Z3),(Hd-12,K1)): a[y,11:Wd-11]=c
    sc=(Z5 if gold else (Z4 if bronze else K6))
    for x in range(12,Wd-12,3): put(a,x,7,sc); put(a,x,Hd-8,sc)
    for y in range(12,Hd-12,3): put(a,7,y,sc); put(a,Wd-8,y,sc)
    stud={'k':INK,'W':CR,'g':Z4 if (gold or bronze) else K5,'d':Z2 if (gold or bronze) else K3,'s':Z1 if (gold or bronze) else K2}
    ST=[".kkk.","kWgdk","kgdsk","kdssk",".kkk."]
    def sa(cx,cy): stamp(a,ST,cx-2,cy-2,stud)
    if r=='common':
        for (x0,y0) in ((0,0),(Wd-3,0),(0,Hd-3),(Wd-3,Hd-3)): a[y0:y0+3,x0:x0+3]=T
    if r=='rare':
        # square corner plates standing proud, studs along the sides
        PL=["kkkkkkkkkkk","kZZZZZZZZZk","kZdddddddZk","kZdgggggdZk","kZdgWWWgdZk","kZdgWhWgdZk","kZdgWWWgdZk","kZdgggggdZk","kZdddddddZk","kZZZZZZZZZk","kkkkkkkkkkk"]
        PL=["kkkkkkkkkkk","kdddddddddk","kdcccccccdk","kdc.....cdk","kdc.ghg.cdk","kdc.hWh.cdk","kdc.ghg.cdk","kdc.....cdk","kdcccccccdk","kdddddddddk","kkkkkkkkkkk"]
        pal={'k':INK,'d':Z3,'c':Z1,'g':B2,'h':B1,'W':CR}
        for (x0,y0,fx,fy) in ((0,0,False,False),(Wd-11,0,True,False),(0,Hd-11,False,True),(Wd-11,Hd-11,True,True)): stamp(a,[r_.replace('.','c') for r_ in PL],x0,y0,pal,fx,fy)
        for y in (Hd//2-12,Hd//2,Hd//2+12): sa(6,y); sa(Wd-7,y)
        for x in (36,68): sa(x,6); sa(x,Hd-7)
    if r=='legendary':
        for (cx,cy) in ((6,6),(Wd-7,6),(6,Hd-7),(Wd-7,Hd-7)): sa(cx,cy)
        for y in (30,58,86,114,142): sa(6,y); sa(Wd-7,y)
        for x in (30,52,74): sa(x,Hd-7)
        pal={'k':INK,'Y':Z4,'y':Z3,'o':Z2,'c':CR}
        spike=["....k....","...kck...","..kYcYk..",".kYYcYYk.",".kYyYyYk.","kYYyYyYok","kYyyYyyok","kYyyyyyok"]
        for x,skip in ((14,False),(34,False),(52,False),(70,True),(90,False)):
            if skip: stamp(a,["kYyk","kYyk","kYok","kYok","kkkk"],x-2,0,pal); a[3:6,x+3]=INK
            else: stamp(a,spike,x-4,0,pal)
    return a
if __name__=='__main__':
    import os; os.makedirs('art/pixellab-cards-boosters/frames2',exist_ok=True)
    W_=Image.new('RGBA',(6*230,380),(52,44,48,255))
    for i,(f,r) in enumerate([(f,r) for f in 'AB' for r in ('common','rare','legendary')]):
        a=(frameA if f=='A' else frameB)(r); Image.fromarray(a).save(f'art/pixellab-cards-boosters/frames2/frame_{f}_{r}.png')
        W_.alpha_composite(Image.fromarray(a).resize((208,344),Image.NEAREST),(i*230+10,10))
    W_.convert('RGB').save('/tmp/fr2.png')
