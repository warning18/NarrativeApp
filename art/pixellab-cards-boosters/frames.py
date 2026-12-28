"""Card frame samples, 104x172, transparent centre, 11 px border: A = today's metals refined into ONE family (bevelled band, larger window, rarity in the silhouette),
B = bolder iron + leather with studs that count up with rarity and a broken crown edge for legendary. By code, Apollo palette, 0 gens.
python3 frames.py -> frames/frame_<A|B>_<common|rare|legendary>.png"""
import numpy as np
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=H('090A14'); N0=H('10141F'); N1=H('151D28'); N2=H('202E37'); G1=H('394A50'); G2=H('577277'); G3=H('819796'); G4=H('A8B5B2'); G5=H('C7CFCC'); W=H('EBEDE9')
B1=H('4F8FBA'); B2=H('73BED3'); B3=H('A4DDDB')
Y0=H('BE772B'); Y1=H('DE9E41'); Y2=H('E8C170'); Y3=H('F2C14E'); CR=H('FFF6E0'); BR0=H('4D2B32'); BR1=H('7A4841'); BR2=H('AD7757'); BR3=H('C09473'); RD=H('A53030'); RD2=H('CF573C')
T=(0,0,0,0)
Wd,Hd=104,172
def blank(): return np.zeros((Hd,Wd,4),np.uint8)
def rect(a,x0,y0,x1,y1,c): a[y0:y1+1,x0:x1+1]=c
def band(a,x0,y0,x1,y1,t,hi,mid,lo,ink=INK):
    """a rectangular band of thickness t between the outer rect and the inner rect: ink outside, hi top-left, lo bottom-right"""
    rect(a,x0,y0,x1,y1,ink)
    rect(a,x0+1,y0+1,x1-1,y1-1,mid)
    a[y0+1,x0+1:x1]=hi; a[y0+1:y1,x0+1]=hi
    a[y1-1,x0+1:x1]=lo; a[y1-1,x0+1:x1]=lo; a[y0+1:y1,x1-1]=lo
    # hollow the inside
    rect(a,x0+t,y0+t,x1-t,y1-t,T)
    # inner ink line
    a[y0+t-1,x0+t-1:x1-t+2]=ink; a[y1-t+1,x0+t-1:x1-t+2]=ink; a[y0+t-1:y1-t+2,x0+t-1]=ink; a[y0+t-1:y1-t+2,x1-t+1]=ink
def put(a,x,y,c):
    if 0<=x<Wd and 0<=y<Hd: a[y,x]=c
def stamp(a,rows,x0,y0,pal):
    for dy,row in enumerate(rows):
        for dx,ch in enumerate(row):
            if ch!='.': put(a,x0+dx,y0+dy,pal[ch])
def mirror_x(rows): return [r[::-1] for r in rows]
# ---------------------------------------------------------------- rings
def ring(a,off,th,hi,mid,lo):
    """one ring of thickness th at offset off from the outer edge: hi on top/left, lo on bottom/right, mid between"""
    x0,y0,x1,y1=off,off,Wd-1-off,Hd-1-off
    for k in range(th):
        c=hi if k==0 else (lo if k==th-1 else mid)
        a[y0+k,x0+k:x1-k+1]=hi if k==0 else mid          # top
        a[y1-k,x0+k:x1-k+1]=lo if k==0 else mid         # bottom (k counts inward)
    # sides
    for k in range(th):
        a[y0+k:y1-k+1,x0+k]=hi if k==0 else mid
        a[y0+k:y1-k+1,x1-k]=lo if k==0 else mid
    # inner edge shade
    for k in (th-1,):
        a[y0+k,x0+k:x1-k+1]=mid if th>2 else a[y0+k,x0+k]
def inkring(a,off):
    x0,y0,x1,y1=off,off,Wd-1-off,Hd-1-off
    a[y0,x0:x1+1]=INK; a[y1,x0:x1+1]=INK; a[y0:y1+1,x0]=INK; a[y0:y1+1,x1]=INK
def hollow(a,off):
    a[off:Hd-off,off:Wd-off]=T
def plinth(a,off,hi,mid,lo):
    """the thicker bottom edge: a 3 px shelf above the bottom ring"""
    y=Hd-1-off-2
    for k,c in enumerate((hi,mid,lo)): a[y-3+k+1:y-3+k+2,off:Wd-off]=c
# ---------------------------------------------------------------- A: one family, 9 px stack, silhouette tells the rarity
def frameA(r):
    a=blank(); hi,mid,lo,hi2={'common':(G4,G2,G1,G3),'rare':(W,G3,G2,G4),'legendary':(CR,Y2,Y0,Y3)}[r]
    inkring(a,0); ring(a,1,2,hi,mid,lo); 
    for off in (3,4,5,6): inkring(a,off) if False else None
    # fill the band between offsets 1..7
    for k in range(1,8):
        x0,y0,x1,y1=k,k,Wd-1-k,Hd-1-k
        c=hi if k==1 else (lo if k==7 else mid)
        a[y0,x0:x1+1]=c; a[y1,x0:x1+1]=lo if k>1 else lo; a[y0:y1+1,x0]=c; a[y0:y1+1,x1]=lo if k>1 else lo
    for k in range(2,7):               # a bevel: lit top-left half, shaded bottom-right half of the band
        x0,y0,x1,y1=k,k,Wd-1-k,Hd-1-k
        a[y0,x0:x1+1]=mid if k>2 else hi2; a[y0:y1+1,x0]=mid if k>2 else hi2
    inkring(a,0); inkring(a,8)
    hollow(a,9)
    # the thicker bottom: a shelf of 3 rows above the inner ink line
    for y,c in ((Hd-12,INK),(Hd-11,hi2),(Hd-10,mid)): a[y,9:Wd-9]=c
    # ornaments by rarity (the silhouette changes, not only the colour)
    if r=='common':
        # square corners cut by one notch, small ticks
        for (x0,y0) in ((0,0),(Wd-2,0),(0,Hd-2),(Wd-2,Hd-2)): a[y0:y0+2,x0:x0+2]=T
        for x in (26,52,78): a[0:2,x]=T; a[Hd-2:Hd,x]=T
    if r=='rare':
        # corner brackets that stand a little proud of the band, and a gem on a bezel at the top centre
        for (x0,y0,fx,fy) in ((0,0,1,1),(Wd-1,0,-1,1),(0,Hd-1,1,-1),(Wd-1,Hd-1,-1,-1)):
            for k in range(0,13):
                put(a,x0+fx*k,y0+fy*0,INK); put(a,x0+fx*k,y0+fy*1,W); put(a,x0+fx*k,y0+fy*2,hi2)
                put(a,x0+fx*0,y0+fy*k,INK); put(a,x0+fx*1,y0+fy*k,W); put(a,x0+fx*2,y0+fy*k,hi2)
            for k in range(0,4): put(a,x0+fx*(13),y0+fy*k,INK); put(a,x0+fx*k,y0+fy*13,INK)
            put(a,x0+fx*5,y0+fy*5,B1); put(a,x0+fx*4,y0+fy*4,B2)
        stamp(a,["...kkkkk...","..kB1B2B3k..".replace('B1','b').replace('B2','c').replace('B3','d'),".kbBcWcBbk.","..kbcdcbk..","...kkkkk..."],0,0,{}) if False else None
        gem=[".kkkkkkk.","kbBBBBbk.".replace('.','',0),"kbBWBBbk","kbBBBBbk",".kbbbbk.","..kkkk.."]
        stamp(a,["..kkkkkkk..",".kbBBBBBbk.","kbBBWWBBBbk","kbBBWBBBBbk",".kbBBBBBbk.","..kkkkkkk.."],46,-1,{'k':INK,'b':H('3C5E8B'),'B':B1,'W':B3})
        stamp(a,["..kkkkkkk..",".kbBBBBBbk.","kbBBWWBBBbk","kbBBWBBBBbk",".kbBBBBBbk.","..kkkkkkk.."][::-1],46,Hd-5,{'k':INK,'b':H('3C5E8B'),'B':B1,'W':B3})
    if r=='legendary':
        pts={'k':INK,'Y':Y2,'y':Y1,'o':Y0,'c':CR}
        crown=["k....k....k","kk..kYk..kk",".kk.kYk.kk.","kYkkYYYkkYk","kYYYYcYYYYk","kYYyYYYyYYk",".kkkkkkkkk."]
        for (x0,y0,fx,fy) in ((0,0,0,0),(Wd-11,0,1,0),(0,Hd-7,0,1),(Wd-11,Hd-7,1,1)):
            rows=crown[::-1] if fy else crown
            if fx: rows=[w[::-1] for w in rows]
            stamp(a,rows,x0,y0,pts)
        crest=["......k......","....k.kYk.k..","...kYkkYkkYk.","..kYYYYcYYYYk",".kYYcYYYYcYYk",".kkkkkkkkkkk."]
        crest=[".........k.........",".......k.kYk.k.....".replace(".....",".",1)[:19],"......kYkkYkkYk....".replace("....",".",1)[:19],".....kYYYkYYYkYYk..".replace("..","",1)[:19],"....kYYcYYYYYcYYYk.","...kYYYYyYYYyYYYYYk","..kYYyyYYYYYYYyyYYk","..kkkkkkkkkkkkkkkkk"]
        crest=[r.ljust(19,'.')[:19] for r in crest]
        stamp(a,crest,42,0,pts); stamp(a,crest[::-1],42,Hd-8,pts)
        fin=[".kk.","kYYk","kYcYk"[:4],"kYYk",".kk."]
        for y in (40,83,126): stamp(a,fin,-2+2,y,pts); stamp(a,fin,Wd-4-0,y,pts)
    return a
# ---------------------------------------------------------------- B: iron and leather, studs that count up
def frameB(r):
    a=blank(); gold=(r=='legendary')
    inkring(a,0)
    # iron plate: 4 px
    for k in range(1,5):
        x0,y0,x1,y1=k,k,Wd-1-k,Hd-1-k
        c=G4 if k==1 else (G2 if k<4 else G1)
        lo=G1 if k<4 else N2
        a[y0,x0:x1+1]=c; a[y0:y1+1,x0]=c; a[y1,x0:x1+1]=lo; a[y0:y1+1,x1]=lo
    inkring(a,5)
    # leather band: 4 px (gold inlay for the legendary), a stitched line along its middle
    l0,l1,l2,l3=(Y2,Y1,Y0,BR0) if gold else (BR2,BR1,BR0,INK)
    for k,c in zip(range(6,10),(l0,l1,l1,l2)):
        x0,y0,x1,y1=k,k,Wd-1-k,Hd-1-k
        a[y0,x0:x1+1]=c; a[y1,x0:x1+1]=c; a[y0:y1+1,x0]=c; a[y0:y1+1,x1]=c
    for x in range(10,Wd-10,3):
        a[7,x]=(Y3 if gold else BR3); a[Hd-8,x]=(Y3 if gold else BR3)
    for y in range(10,Hd-10,3):
        a[y,7]=(Y3 if gold else BR3); a[y,Wd-8]=(Y3 if gold else BR3)
    inkring(a,10)
    hollow(a,11)
    for y,c in ((Hd-14,INK),(Hd-13,G3),(Hd-12,G2),(Hd-11,N2)): a[y,11:Wd-11]=c
    stud={'k':INK,'W':W,'g':G4,'d':G2,'s':G1}
    st5=[".kkk.","kWgdk","kgdsk","kdssk",".kkk."]
    def stud_at(cx,cy): stamp(a,st5,cx-2,cy-2,stud)
    if r=='common':
        # cut corners, nothing else: plain notched plate
        for (x0,y0) in ((0,0),(Wd-3,0),(0,Hd-3),(Wd-3,Hd-3)): a[y0:y0+3,x0:x0+3]=T
        for x in (30,52,74): a[0,x]=T
    if r=='rare':
        for (x0,y0) in ((0,0),(Wd-2,0),(0,Hd-2),(Wd-2,Hd-2)): a[y0:y0+2,x0:x0+2]=T
        for (cx,cy) in ((6,6),(Wd-7,6),(6,Hd-7),(Wd-7,Hd-7)): stud_at(cx,cy)
        for y in (Hd//2-8,Hd//2+8): stud_at(6,y); stud_at(Wd-7,y)
    if r=='legendary':
        for (cx,cy) in ((6,6),(Wd-7,6),(6,Hd-7),(Wd-7,Hd-7)): stud_at(cx,cy)
        for y in (30,58,86,114,142): stud_at(6,y); stud_at(Wd-7,y)
        for x in (30,52,74): stud_at(x,6); stud_at(x,Hd-7)
        pal={'k':INK,'Y':Y2,'y':Y1,'o':Y0,'c':CR}
        spike=["....k....","...kck...","..kYcYk..",".kYYcYYk.",".kYyYyYk.","kYYyYyYok","kYyyYyyok","kYyyyyyok"]
        for x,skip in ((14,False),(34,False),(52,False),(70,True),(90,False)):
            if skip: stamp(a,["kYyk","kYyk","kYok","kYok","kkkk"],x-2,0,pal); a[3:6,x+3]=INK   # the broken tooth: a stub with a crack
            else: stamp(a,spike,x-4,0,pal)
    return a
if __name__=='__main__':
    for r in ('common','rare','legendary'):
        Image.fromarray(frameA(r)).save(f'art/pixellab-cards-boosters/frames/frame_A_{r}.png'); Image.fromarray(frameB(r)).save(f'art/pixellab-cards-boosters/frames/frame_B_{r}.png')
    W_=Image.new('RGBA',(6*230,380),(52,60,76,255))
    for i,(f,r) in enumerate([(f,r) for f in 'AB' for r in ('common','rare','legendary')]):
        im=Image.open(f'art/pixellab-cards-boosters/frames/frame_{f}_{r}.png').convert('RGBA'); W_.alpha_composite(im.resize((208,344),Image.NEAREST),(i*230+10,10))
    W_.convert('RGB').save('/tmp/fr.png')
