"""Direction B packets: closed gear from the generated leather pack (PixelLab, gearB_0_s1), the other kinds by palette map + stamp swap, cracked and open by code."""
import sys,math
sys.path.insert(0,'art/pixellab-packets'); sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import draw2 as D2
from packetB import emblem_art
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
SRC='art/pixellab-cards-boosters/raw/gearB_0_s1.png'
INK=(9,10,20,255); OUT=(16,20,31)
MAPS={
 'gear':{},
 'supplies':{'341C27':'4D2B32','4D2B32':'7A4841','602C2C':'AD7757','7A4841':'C09473','AD7757':'D7B594','C09473':'E7D5B3','D7B594':'EBEDE9','E7D5B3':'FFF6E0','241527':'25562E','411D31':'468232'},
 'crows':{'341C27':'10141F','4D2B32':'151D28','602C2C':'1E1D39','7A4841':'202E37','AD7757':'402751','C09473':'7A367B','D7B594':'819796','E7D5B3':'A8B5B2','241527':'A8B5B2','411D31':'819796'},
}
STAMPC={'gear':H('151D28'),'supplies':H('25562E'),'crows':H('A8B5B2')}
DISC={'gear':H('602C2C'),'supplies':H('AD7757'),'crows':H('1E1D39')}
def base_closed(kind,tall=0):
    a=np.array(Image.open(SRC).convert('RGBA')); a=a[4:92]                 # 48x88
    a=np.concatenate([np.zeros((88,1,4),np.uint8),a[:,2:46],np.zeros((88,1,4),np.uint8)],axis=1)   # 46 wide
    anvil=(a[...,:3]==np.array(H('151D28'))).all(-1)&(a[...,3]>0)
    a[anvil,:3]=DISC['gear']                                                   # the anvil out, the disc stays
    # tall: repeat a plain stretch of the body to reach 102
    if tall:
        slab=a[30:30+tall].copy(); a=np.concatenate([a[:30],slab,a[30:]],axis=0)
    m=MAPS[kind]
    if m:
        out=a.copy(); lut={H(k):H(v) for k,v in m.items()}
        for y in range(a.shape[0]):
            for x in range(46):
                if a[y,x,3] and tuple(a[y,x,:3]) in lut: out[y,x,:3]=lut[tuple(a[y,x,:3])]
        a=out
    # the stamp
    mk=emblem_art(kind) if kind!='gear' else emblem_art('gear')
    mh,mw=mk.shape
    if mh>26 or mw>32:   # fit the disc
        k=max(mh/26,mw/32); mk=np.array(Image.fromarray((mk*255).astype(np.uint8)).resize((int(mw/k),int(mh/k)),Image.NEAREST))>127; mh,mw=mk.shape
    cy=58+tall-mh//2; cx=23-mw//2
    for y in range(mh):
        for x in range(mw):
            if mk[y,x]: a[cy+y,cx+x,:3]=STAMPC[kind]; a[cy+y,cx+x,3]=255
    return a
def cracked(a,kind):
    a=a.copy(); h=a.shape[0]
    # the knot and twine cut: a split down the top pleats, a jagged tear, a crack through the stamp
    for y in range(3,34):
        x=23+int(2.2*math.sin(y*0.8)); a[y,x-1]=INK; a[y,x]=0 if y<20 else INK; a[y,x+1]=INK
    for k in range(26):
        x=22+int(2.5*math.sin(k*0.9)); y=46+k+(h-88)
        if 0<=y<h: a[y,x]=INK
    return a
def open_(kind,tall=0):
    full=base_closed(kind,tall); h=full.shape[0]
    body=full[34:]                                  # below the crimp: the pack's body
    H2=146+tall; a=np.zeros((H2,46,4),np.uint8); a[H2-body.shape[0]:]=body
    top=H2-body.shape[0]
    # a torn zig-zag mouth: the top edge of the body; the old crimp folded down as two flaps
    tear=[0,1,0,2,1,0,1,2,0,1]
    for x in range(1,45):
        y=top+tear[x%len(tear)]
        a[top:y+1,x]=0
        if a[y+1,x,3]: a[y+1,x]=INK
    # the crimp, folded: take the top 22 rows of the closed pack, squash each half into a flap on the sides of the mouth
    crimp=full[4:26]
    for side,(x0,x1) in enumerate(((2,16),(30,44))):
        for k in range(14):
            for w in range(x1-x0):
                src=crimp[(k*22)//14, (x0+w)]
                if src[3]: 
                    yy=top-2+k//2+ (w//6 if side==0 else (x1-x0-w)//6)
                    a[yy,x0+w]=src
    # the card backs rising, bottom aligned in the mouth
    backs=[np.array(D2.card_back2(22,34).convert('RGBA')) for _ in range(3)]
    for (bx,by) in ((5,top-30),(19,top-38),(12,top-46)):
        for y in range(34):
            for x in range(22):
                if backs[0][y,x,3] and 0<=by+y<H2 and (not a[by+y,bx+x,3] or by+y<top-2): a[by+y,bx+x]=backs[0][y,x]
    # re-outline
    al=a[...,3]>0; pad=np.pad(al,1); ring=np.zeros_like(pad)
    for dx,dy in((1,0),(-1,0),(0,1),(0,-1)): ring|=np.roll(np.roll(pad,dx,1),dy,0)
    ring&=~pad; ring=ring[1:-1,1:-1]; a[ring]=INK
    return a
if __name__=='__main__':
    import os; os.makedirs('art/pixellab-cards-boosters/packets/B',exist_ok=True)
    W=Image.new('RGBA',(9*104,330),(52,60,76,255)); x=6
    for kind,tall in (('gear',0),('supplies',0),('crows',14)):
        c=base_closed(kind,tall)
        for st,a in (('closed',c),('cracked',cracked(c,kind)),('open',open_(kind,tall))):
            im=Image.fromarray(a); im.save(f'art/pixellab-cards-boosters/packets/B/packet_B_{kind}_{st}.png'); W.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x,4)); x+=104
    W.convert('RGB').save('/tmp/pB2.png')
