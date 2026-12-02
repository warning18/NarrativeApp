"""Four Tower door icons drawn in code (0 gens): Event ?, Market coin, Rest campfire, Elite skull.
12x12 hand-drawn maps for the rail; the 24 px sign is the same drawing at x2 with a one-pixel ink outline. python3 art/pixellab-doors/draw.py"""
from PIL import Image,ImageDraw
import numpy as np
K=(9,10,20);P=(239,237,232);G=(201,162,75);g=(158,122,52);S=(185,162,122);R=(193,18,26);r=(142,20,26);O=(222,158,65);Y=(255,226,120);B=(122,72,65);W=(255,255,255)
C={'K':K,'P':P,'G':G,'g':g,'S':S,'R':R,'r':r,'O':O,'Y':Y,'B':B,'W':W}
MAPS={
'event':["..PPPPPP....",".PPPPPPPP...",".PP....PPP..","......PPP...",".....PPP....","....PPP.....","....PP......","....PP......","............","....PP......","....PP......","............"],
'market':["...GGGGGG...","..GGYYYGGg..",".GGYGGGGGGg.",".GYGGggGGGg.",".GYGGgGGGGg.",".GYGGgGGGGg.",".GGGGgGGGGg.",".GGGGggGGGg.",".GGGGGGGGgg.","..GGGGGGgg..","...gggggg...","............"],
'rest':["......O.....","......OO....",".....OOO.O..",".....OYOOO..","....OOYYOO..","...OOYYYYO..","...OOYYYYOO.","...OOOYYOOO.","..BB.OOOO.BB",".BBBBBBBBBB.","BB..BBBB..BB","............"],
'elite':["...RRRRRR...","..RRRRRRRR..",".RRRRRRRRRR.",".RKKRRRRKKR.",".RKKRRRRKKR.",".RRRRKKRRRR.","..RRRKKRRR..","...RRRRRR...","...RKRKRKR..","...RRRRRR...","............","............"]}
def make(name):
    rows=MAPS[name];a=np.zeros((12,12,4),'uint8')
    for y,row in enumerate(rows):
        for x,ch in enumerate(row[:12]):
            if ch in C:a[y,x]=C[ch]+(255,)
    return Image.fromarray(a,'RGBA')
def sign24(im12):
    big=im12.resize((24,24),Image.NEAREST);a=np.array(big);al=a[...,3]>0
    # one-pixel ink outline around the x2 drawing
    pad=np.pad(al,1);out=np.zeros_like(pad)
    for dy in (-1,0,1):
        for dx in (-1,0,1):
            out|=np.roll(np.roll(pad,dy,0),dx,1)
    ring=out&~pad;canvas=np.zeros((26,26,4),'uint8');canvas[1:-1,1:-1]=a
    canvas[ring]=K+(255,);return Image.fromarray(canvas,'RGBA').crop((0,0,26,26))
if __name__=='__main__':
    for n in MAPS:
        m=make(n);m.save(f'art/pixellab-doors/final/door_{n}_12.png');sign24(m).save(f'art/pixellab-doors/final/door_{n}_24.png')
    B_=Image.new('RGB',(900,330),(40,42,56));d=ImageDraw.Draw(B_)
    d.text((8,6),'rail box 11x12 (drawn x6, on the dark rail) | card sign box (24 px sign drawn x4, on the paper and the dark card)',fill='white')
    x=10
    for n in MAPS:
        m=make(n);s=m.resize((72,72),Image.NEAREST);B_.paste(s,(x,26),s);d.text((x,102),n+' 12 px',fill='white')
        s24=sign24(m);pb=Image.new('RGBA',(26,26),(239,237,232,255));pb.alpha_composite(s24);B_.paste(pb.convert('RGB').resize((104,104),Image.NEAREST),(x,130));
        dk=Image.new('RGBA',(26,26),(9,10,20,255));dk.alpha_composite(s24);B_.paste(dk.convert('RGB').resize((104,104),Image.NEAREST),(x,240-0)) if False else None
        x+=120
    # a rail mock: four 12 px signs in a row at 1x, 2x
    B_.paste(Image.new('RGB',(400,100),(20,20,30)),(500,26));d.text((506,28),'on the rail, 1x and 2x',fill='white');xx=506
    for n in MAPS:
        m=make(n);B_.paste(m,(xx,52),m);s2=m.resize((24,24),Image.NEAREST);B_.paste(s2,(xx,74),s2);xx+=42
    B_.paste(Image.new('RGB',(400,150),(239,237,232)),(500,150));d.text((506,152),'on a paper card, 24 px sign at 1x and 2x',fill=(9,10,20));xx=506
    for n in MAPS:
        s=sign24(make(n));B_.paste(s,(xx,172),s);B_.paste(s.resize((52,52),Image.NEAREST),(xx,202),s.resize((52,52),Image.NEAREST));xx+=64
    B_.save('docs/art/boards/tower-doors.png')
