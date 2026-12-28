"""Pack-opening in-between frames by hand (0 gens), 46x146, bottom-aligned with the closed pack (88 rows). python3 openFrames.py <kind>"""
import sys,numpy as np
from PIL import Image
kind=sys.argv[1] if len(sys.argv)>1 else 'gear'
P='art/handoff/cards-boosters-samples/packets/B/'
C=np.array(Image.open(P+f'packet_B_{kind}_closed.png').convert('RGBA')); O=np.array(Image.open(P+f'packet_B_{kind}_open.png').convert('RGBA'))
INK=np.array([9,10,20,255],np.uint8); T=np.array([0,0,0,0],np.uint8)
CH=146; OY=CH-88
def canvas(body,oy=OY):
    c=np.zeros((CH,46,4),np.uint8); h=body.shape[0]; c[CH-h:]=body; return c
def fill_region(a,x0,x1,y0,y1,src_y0):
    for y in range(y0,y1): a[y,x0:x1]=a[src_y0+((y-y0)%4),x0:x1]
def cardgroup():
    # the card backs of the open pack: rows above the body
    al=O[...,3]>0; rows=np.where(al.any(1))[0]; top=rows.min(); return O[top:top+48].copy(),top
CG,top=cardgroup()
def peek(a,n,mouth_y):
    # show the top n rows of the card group above the mouth, behind the pack
    for r in range(n):
        y=mouth_y-n+r
        if 0<=y<a.shape[0]:
            row=CG[r]; m=row[:,3]>0; a[y][m]=row[m]
def split_crimp(a,y0,spread,drop,mouth_y_off=0):
    # tear the crimped top (rows y0..y0+11) in two halves folded outwards
    top=a[y0:y0+12].copy(); a[y0:y0+12]=T
    for x in range(46):
        side=-1 if x<23 else 1
        dist=abs(x-22.5)/23.0
        dx=int(round(side*spread*(0.4+dist))); dy=int(round(drop*(0.3+dist*1.2)))
        for y in range(12):
            if top[y,x,3]:
                xx=x+dx; yy=y0+y+dy
                if 0<=xx<46 and 0<=yy<a.shape[0]: a[yy,xx]=top[y,x]
    return a
def frames():
    out={}
    base=C.copy()
    nok=base.copy()                                   # no knot, no tails
    for y in range(8,14): nok[y,19:30]=nok[7,19:30] if y<11 else nok[11,19:30]
    for y in range(14,26): nok[y,12:36]=nok[26+(y%3),12:36]
    # 1 cord pulled: taut cord from the band to a lifted knot and two tails up and right
    f1=nok.copy()
    for t in range(0,10):
        yy=12-t//2-(1 if t>4 else 0); f1[yy:yy+2,14+t]=INK; f1[yy:yy+2,32-t]=INK
    f1[2:8,21:28]=INK; f1[3:7,22:27]=np.array([122,72,65,255],np.uint8); f1[3:5,22:25]=np.array([192,148,115,255],np.uint8)
    for k in range(8): f1[1-k//3:3-k//3,27+k]=INK; f1[0-k//3:1-k//3+0,26+k]=np.array([122,72,65,255],np.uint8) if (1-k//3)>=0 else INK
    out['1_cord_pulled']=canvas(f1)
    # 2 knot undone: the cord loose, hanging, the crimp parting
    f2=nok.copy()
    for k in range(20): f2[13+k,17-int(3*np.sin(k*0.45))]=INK; f2[13+k,18-int(3*np.sin(k*0.45))]=np.array([122,72,65,255],np.uint8)
    for k in range(17): f2[13+k,31+int(3*np.sin(k*0.5+1))]=INK; f2[13+k,32+int(3*np.sin(k*0.5+1))]=np.array([122,72,65,255],np.uint8)
    f2[2:9,22]=INK; f2[3:8,23]=np.array([77,43,50,255],np.uint8)
    out['2_knot_undone']=canvas(f2)
    # 3 crimp unfolding: the halves fold outward, the mouth dark, card tops peeking
    f3=nok.copy(); f3[:14]=nok[:14]
    f3=split_crimp(f3,0,2,3)
    for y in range(0,9):
        for x in range(14,32):
            if f3[y,x,3]==0: f3[y,x]=INK
    f3=np.concatenate([np.zeros((10,46,4),np.uint8),f3],axis=0)
    c3=canvas(f3)
    peek(c3,9,CH-98+10)
    out['3_crimp_unfolding']=c3
    out['4_mouth_open']=O.copy() if O.shape[0]==CH else canvas(O)
    # 5 slumped empty: squashed body, the flaps folded wide, an empty dark mouth, no cards
    body=nok[11:]; keep=[y for y in range(body.shape[0]) if y%5!=3]; body=body[keep]       # about 20 percent shorter
    f5=np.zeros((body.shape[0]+16,46,4),np.uint8); f5[16:]=body
    tops=nok[:14].copy(); f5[0:14]=tops
    f5=split_crimp(f5,0,4,5)
    for y in range(0,14):
        for x in range(7,39):
            if f5[y,x,3]==0: f5[y,x]=INK
    for x in range(7,39):
        if f5[13,x,3] and (f5[13,x,:3]==INK[:3]).all(): f5[13,x]=np.array([77,43,50,255],np.uint8)
    out['5_slumped_empty']=canvas(f5)
    return out
if __name__=='__main__':
    import os; D='art/handoff/pack-opening/'+kind+'/'; os.makedirs(D,exist_ok=True)
    fr=frames(); fr0=canvas(C); fr={'0_closed':fr0,**fr}
    W=Image.new('RGBA',(len(fr)*200,146*4+16),(52,60,76,255))
    for i,(k,a) in enumerate(fr.items()):
        Image.fromarray(a).save(D+f'pack_{kind}_open_{k}.png'); W.alpha_composite(Image.fromarray(a).resize((184,584),Image.NEAREST),(i*200+8,8))
    W.convert('RGB').save(f'docs/art/boards/pack-opening-{kind}.png')
