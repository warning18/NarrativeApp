"""Card frames v3 (Manager's notes): ALL FIVE TIERS, one neutral dark warm iron body, today's rarity colours as the ACCENT (gem, corner plates, medallion, inlay) on top of the shapes.
Today's accents: common grey, uncommon copper, rare silver-ice, epic amber, legendary white-gold. A = refined family, B = bolder iron + leather with studs 0/4/8/14/20 and a crown. Code. python3 frames3.py"""
import sys
sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import frames2 as F
from frames2 import H,INK,K0,K1,K2,K3,K4,K5,K6,T,Wd,Hd,blank,put,stamp,ringfill,ink,band,shelf
ACC={ # (dark, mid, light, hot) per tier; mid lightness ~71 < 89 < 128 < 163 < 195
 'common':(H('202E37'),H('394A50'),H('577277'),H('819796')),
 'uncommon':(H('602C2C'),H('884B2B'),H('AD7757'),H('C09473')),
 'rare':(H('3C5E8B'),H('4F8FBA'),H('73BED3'),H('A4DDDB')),
 'epic':(H('A23E8C'),H('DF84A5'),H('DF84A5'),H('EBEDE9')),
 'legendary':(H('E8C170'),H('F2C14E'),H('FFF6E0'),H('FFF6E0')),
}
GEM={'common':None,'uncommon':(H('884B2B'),H('DE9E41')),'rare':(H('4F8FBA'),H('A4DDDB')),'epic':(H('7A367B'),H('C65197')),'legendary':(H('A53030'),H('CF573C'))}
def pal(t):
    d,m,l,h=ACC[t]; g=GEM[t] or (m,l)
    return {'k':INK,'a':d,'b':m,'c':l,'d':h,'e':CR if False else H('FFF6E0'),'g':g[1],'h':g[0],'r':H('A53030'),'s':H('CF573C')}
def crest(t,W_=33):
    rows=F.crest33() if False else None
CREST33=F.CREST33; MEDAL25=F.MEDAL25
def recolour_rows(rows):   # the frames2 art uses letters k a b c d e g h: reuse them with the tier palette
    return rows
def A(t):
    a=blank(); d,m,l,h=ACC[t]
    # one neutral dark warm iron band, with a thin accent line inside
    n=band(a,[(K2,K1),(K3,K2),(K2,K1),(K1,K0),(m,d),(K1,K0)]); shelf(a,n,K4,K3,K1)
    P=pal(t)
    if t=='common':
        for (x0,y0) in ((0,0),(Wd-3,0),(0,Hd-3),(Wd-3,Hd-3)): a[y0:y0+3,x0:x0+3]=T
    if t=='uncommon':
        CAP=["kkkkkkkkk","kcdddddck","kcdbbbbbk","kddbaaaak","kdbak....","kdbak....","kcbak....","kcbak....","kkkkk...."]
        for (x0,y0,fx,fy) in ((0,0,False,False),(Wd-9,0,True,False),(0,Hd-9,False,True),(Wd-9,Hd-9,True,True)): stamp(a,CAP,x0,y0,P,fx,fy)
        for y in (60,112): stamp(a,[".kk.","kcdk",".kk."],0,y,P); stamp(a,[".kk.","kcdk",".kk."],Wd-4,y,P,True)
    if t=='rare':
        for (x0,y0,fx,fy) in ((0,0,False,False),(Wd-11,0,True,False),(0,Hd-8,False,True),(Wd-11,Hd-8,True,True)): stamp(a,F.BOSS,x0,y0,P,fx,fy)
        stamp(a,MEDAL25,40,0,P); stamp(a,MEDAL25,40,Hd-11,P,False,True)
        for y in (60,112): stamp(a,[".kk.","kcgk","kbhk",".kk."],0,y,P); stamp(a,[".kk.","kcgk","kbhk",".kk."],Wd-4,y,P,True)
    if t=='epic':
        PL=["kkkkkkkkkkk","kcccccccccK","kcbbbbbbbck","kcb.....bck","kcb.ghg.bck","kcb.hgh.bck","kcb.ghg.bck","kcb.....bck","kcbbbbbbbck","kcccccccccK","kkkkkkkkkkk"]
        PL=[r.replace('K','k') for r in PL]
        for (x0,y0,fx,fy) in ((0,0,False,False),(Wd-11,0,True,False),(0,Hd-11,False,True),(Wd-11,Hd-11,True,True)): stamp(a,[r.replace('.','b') for r in PL],x0,y0,P,fx,fy)
        stamp(a,MEDAL25,40,0,P); stamp(a,MEDAL25,40,Hd-11,P,False,True)
        for y in (46,86,126): stamp(a,[".kk.","kcgk","kbhk",".kk."],0,y,P); stamp(a,[".kk.","kcgk","kbhk",".kk."],Wd-4,y,P,True)
    if t=='legendary':
        for (x0,y0,fx,fy) in ((0,0,False,False),(Wd-11,0,True,False),(0,Hd-7,False,True),(Wd-11,Hd-7,True,True)): stamp(a,F.CROWN_CORNER,x0,y0,P,fx,fy)
        stamp(a,CREST33,36,0,P); stamp(a,CREST33,36,Hd-11,P,False,True)
        for y in (46,86,126): stamp(a,F.FINIAL,0,y,P); stamp(a,F.FINIAL,Wd-4,y,P,True)
    return a
def B(t):
    a=blank(); d,m,l,h=ACC[t]; P=pal(t)
    ink(a,0)
    for i,(tl,br) in enumerate([(K3,K1),(K2,K1),(K2,K0),(K1,K0)]): ringfill(a,1+i,tl,br)
    ink(a,5)
    for i,(tl,br) in enumerate([(h,m),(l,m),(m,d),(d,d)]): ringfill(a,6+i,tl,br)       # the accent inlay
    ink(a,10); a[11:Hd-11,11:Wd-11]=T
    for y,c in ((Hd-15,INK),(Hd-14,l),(Hd-13,m),(Hd-12,K1)): a[y,11:Wd-11]=c
    for x in range(12,Wd-12,3): put(a,x,7,h); put(a,x,Hd-8,h)
    for y in range(12,Hd-12,3): put(a,7,y,h); put(a,Wd-8,y,h)
    ST=[".kkk.","kWgdk","kgdsk","kdssk",".kkk."]; stud={'k':INK,'W':H('FFF6E0'),'g':l,'d':m,'s':d}
    def sa(cx,cy): stamp(a,ST,cx-2,cy-2,stud)
    cnt={'common':0,'uncommon':4,'rare':8,'epic':14,'legendary':20}[t]
    cs=[(6,6),(Wd-7,6),(6,Hd-7),(Wd-7,Hd-7)]
    sides=[(6,y) for y in (58,114)]+[(Wd-7,y) for y in (58,114)]
    more=[(6,y) for y in (30,86,142)]+[(Wd-7,y) for y in (30,86,142)]
    tb=[(x,6) for x in (30,52,74)]+[(x,Hd-7) for x in (30,52,74)]
    order=cs+sides+more+tb
    if t=='common':
        for (x0,y0) in ((0,0),(Wd-3,0),(0,Hd-3),(Wd-3,Hd-3)): a[y0:y0+3,x0:x0+3]=T
    else:
        for (cx,cy) in order[:cnt]: sa(cx,cy)
    if t=='rare':
        PL=["kkkkkkkkkkk","kcccccccccK","kcb.......k","kcb.ghg.bck","kcb.hgh.bck","kcb.ghg.bck","kcb.....bck","kcbbbbbbbck","kcccccccccK","kkkkkkkkkkk"] if False else None
        for (cx,cy) in cs: sa(cx,cy)
        stamp(a,MEDAL25,40,Hd-11,P,False,True)
    if t=='epic':
        PLATE=["kkkkkkkkkkk","kdddddddddk","kdcccccccdk","kdcbbbbbcdk","kdcb...bcdk","kdcb.gh.bcdk".replace('.gh.','.g.'),"kdcb...bcdk","kdcbbbbbcdk","kdcccccccdk","kdddddddddk","kkkkkkkkkkk"]
        PLATE=[r.replace('.','b') for r in PLATE]
        for (x0,y0,fx,fy) in ((0,0,False,False),(Wd-11,0,True,False),(0,Hd-11,False,True),(Wd-11,Hd-11,True,True)): stamp(a,PLATE,x0,y0,P,fx,fy)
        CR3=["....k.....k.....k....","...kdk...kdek...kdk...","..kcdck.kcdedck.kcdck.","..kbcbkkbcdddcbkkbcbk.","..kkkkkkkkkkkkkkkkkkk."]
        stamp(a,CR3,41,Hd-5,P,False,True)
    if t=='legendary':
        pl={'k':INK,'Y':h,'y':l,'o':m,'c':H('FFF6E0')}
        spike=["....k....","...kck...","...kYk...","..kYcYk..","..kYcYk..",".kYYcYYk.",".kYyYyYk.","kYYyYyYok","kYyyYyyok","kYyyyyyok"[:9],"kkkkkkkkk"]
        big=["......k......",".....kck.....","....kYcYk....","....kYcYk....","...kYYcYYk...","...kYyryYk...","..kYYyrryYk..","..kYyyyyyyk..",".kYYyyyyyYok.","kYYyyyyyyyYok","kkkkkkkkkkkkk"]
        for x,skip in ((12,False),(26,False),(78,True),(92,False)):
            if skip: stamp(a,["kYyk","kYyk","kYok","kYok","kkkk"],x-2,0,pl); a[3:6,x+3]=INK
            else: stamp(a,spike,x-4,0,pl)
        for (x0,y0,fx,fy) in ((0,Hd-7,False,True),(Wd-11,Hd-7,True,True)): stamp(a,F.CROWN_CORNER,x0,y0,P,fx,fy)
    return a
PIP=["kkkk","kddk","kmmk","kmmk","kddk","kkkk"]
def countmark(a,t,n,y0=2):
    d,m,l,h=ACC[t]; pal={'k':INK,'d':K1,'m':m}
    w=4*n+2*(n-1); x0=52-w//2
    for i in range(n): stamp(a,PIP,x0+i*6,y0,pal)
def withmark(t):
    a=B(t); n={'common':1,'uncommon':2,'rare':3,'epic':4,'legendary':5}[t]
    if t!='legendary':
        countmark(a,t,n); return a
    # legendary: 4 px taller, the body shifted down, a jewelled crest standing above the count mark
    big=np.zeros((Hd+4,Wd,4),np.uint8); big[4:]=a
    countmark(big,t,n,y0=7)
    CRN=["...k...","..kck..",".kYcYk.","kYYryYk","kYyyyYk","kkkkkkk"]
    stamp(big,CRN,45,0,{'k':INK,'Y':ACC['legendary'][0],'y':ACC['legendary'][1],'c':H('FFF6E0'),'r':H('A53030')})
    return big
if __name__=='__main__':
    import os; os.makedirs('art/pixellab-cards-boosters/frames3',exist_ok=True)
    TIERS=('common','uncommon','rare','epic','legendary')
    W_=Image.new('RGBA',(5*230,2*380),(52,44,48,255))
    for r_,(f,fn) in enumerate((('A',A),('B',B))):
        for i,t in enumerate(TIERS):
            a=(withmark(t) if f=='B' else fn(t)); Image.fromarray(a).save(f'art/pixellab-cards-boosters/frames3/frame_{f}_{t}.png'); W_.alpha_composite(Image.fromarray(a).resize((a.shape[1]*2,a.shape[0]*2),Image.NEAREST),(i*230+10,r_*380+10))
    W_.convert('RGB').save('/tmp/fr3.png')
