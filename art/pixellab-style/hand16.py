"""16 px hands of the five strongest frames (silhouette first, light rims so they hold on a dark die)."""
import numpy as np
from PIL import Image
PAL={'I':(255,246,224),'G':(242,193,78),'O':(190,119,43),'D':(9,10,20),'b':(136,75,43),'R':(207,87,60),'S':(129,151,150),'s':(87,114,119),
'T':(173,119,87),'k':(57,74,80),'K':(32,46,55),'g':(168,202,88),'h':(37,86,46),'y':(122,72,65),'c':(231,213,179)}
MAPS={
'sword':['................','................','................','.......II.......','.......II.......','......IIII......','..I....II....I..','.III...II...III.','..I....II....I..','....GGGIIGGG....','..GG...II...GG..','.G.....II.....G.','..GG...II...GG..','....GGGGGGGG....','................','................'],
'hammer':['................','.......bb.......','.......bb.......','.......bb.......','.......bb.......','.......bb.......','.......bb.......','.......bb.......','..SSSSSSSSSSSS..','..SssssssssssS..','..SsRssssssRsS..','..SssssssssssS..','..SSSSSSSSSSSS..','.DDDDDDDDDDDDDD.','.D..D..DD..D..D.','D.c....c....c..D'],
'brush':['.............TT.','............TT..','............TR..','...........TT...','..........TT....','..........TR....','.........TT.....','........SSS.....','.......SkkkS....','......SkkkkkS...','.....SkkkkkkS...','....SkkkkkkkS...','..SSSkkkkkkS....','.SkkkkkkkSS.....','SkkkkkSS........','.SSSS...........'],
}
def img(rows):
    a=np.zeros((16,16,4),np.uint8)
    for y,r in enumerate(rows):
        assert len(r)==16,(y,r)
        for x,ch in enumerate(r):
            if ch!='.': a[y,x]=(*PAL[ch],255)
    return Image.fromarray(a)
def rain():
    a=np.zeros((16,16,4),np.uint8)
    for x,top,sl in ((2,6,0),(5,2,1),(8,4,0),(11,1,-1),(13,7,0)):
        for y in range(top,14):
            xx=x+sl*((y-top)//4)
            a[y,xx]=(*PAL['T'],255)
        a[top,x]=(*PAL['g'],255);a[top+1,x]=(*PAL['h'],255)
    for x in range(1,15):
        if x%2==0 or x in (5,9): a[14,x]=(*PAL['S'],255)
    return Image.fromarray(a)
if __name__=='__main__':
    import sys
    from PIL import Image
    out={n:img(r) for n,r in MAPS.items()};out['rain']=rain()
    sh=Image.new('RGBA',(5*140,140),(30,30,30,255))
    for k,n in enumerate(['pillar','sword','hammer','brush','rain']):
        im=out[n] if n in out else Image.open(f'art/handoff/style-test/frame_{n}_16.png').convert('RGBA')
        if n in out: im.save(f'art/handoff/style-test/frame_{n}_16.png')
        g=im.resize((128,128),Image.NEAREST);sh.paste(g,(k*140+6,6),g)
    sh.save('/tmp/trs/f5_16b.png')
