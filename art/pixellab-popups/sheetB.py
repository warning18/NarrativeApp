import sys; sys.path.insert(0,'art/pixellab-popups')
from sheet import nine,button,FT,P
from PIL import Image,ImageDraw
d='B'
def nine_open(src,w,h,top=8,side=8):
    s=Image.open(src).convert('RGBA'); sw,sh=s.size; o=Image.new('RGBA',(w,h),(0,0,0,0))
    def tile(sx0,sy0,sx1,sy1,dx0,dy0,dx1,dy1):
        t=s.crop((sx0,sy0,sx1,sy1))
        for yy in range(dy0,dy1,t.height):
            for xx in range(dx0,dx1,t.width): o.alpha_composite(t.crop((0,0,min(t.width,dx1-xx),min(t.height,dy1-yy))),(xx,yy))
    tile(0,0,side,top,0,0,side,top); tile(side,0,sw-side,top,side,0,w-side,top); tile(sw-side,0,sw,top,w-side,0,w,top)
    tile(0,top,side,sh,0,top,side,h); tile(side,top,sw-side,sh,side,top,w-side,h); tile(sw-side,top,sw,sh,w-side,top,w,h)
    return o
def nineA(src,w,h,sl): return nine(src,w,h,sl)
W=Image.new('RGBA',(560,400),(30,40,52,255)); dr=ImageDraw.Draw(W)
# bottom sheet at x2 and x3 over a dark "screen"
sh=nine_open(P+'B/sheet_9slice_24x16.png',120,70); dd=ImageDraw.Draw(sh); dd.fontmode='1'
dd.text((10,10),'Place your skill',font=FT(11),fill=(235,237,233,255)); dd.text((10,24),'Tap a face to put it there.',font=FT(9),fill=(199,207,204,255))
sh.alpha_composite(button(P+'B/btn_take.png',50,16,'Place',FT(10),(235,237,233,255)),(10,48)); sh.alpha_composite(button(P+'B/btn_second.png',50,16,'Keep',FT(10),(235,237,233,255)),(64,48))
x2=sh.resize((240,140),Image.NEAREST); W.alpha_composite(x2,(8,24)); dr.text((8,6),'bottom sheet (open bottom) x2',font=FT(12),fill=(231,213,179,255))
# notices
n=nine(P+'B/notice_9slice_16x12.png',120,14,4); nd=ImageDraw.Draw(n); nd.fontmode='1'; nd.text((6,1),'Shortcut: floor 4',font=FT(9),fill=(235,237,233,255))
W.alpha_composite(n.resize((240,28),Image.NEAREST),(270,24)); dr.text((270,6),'one-line notice x2',font=FT(12),fill=(231,213,179,255))
t=nine(P+'B/tooltip_9slice_16.png',72,28,5); td=ImageDraw.Draw(t); td.fontmode='1'; td.text((8,8),'Fire -30%',font=FT(9),fill=(235,237,233,255))
tl=Image.open(P+'B/tooltip_tail_9x5.png').convert('RGBA'); T=Image.new('RGBA',(72,36),(0,0,0,0)); T.alpha_composite(t,(0,0)); T.alpha_composite(tl,(32,27))
W.alpha_composite(T.resize((144,72),Image.NEAREST),(270,80)); dr.text((270,62),'tooltip + tail x2',font=FT(12),fill=(231,213,179,255))
# states x3
dr.text((8,176),'states x3: take, take pressed, second, second pressed, disabled, close, close pressed',font=FT(12),fill=(231,213,179,255))
x=8
for i,(nme,l) in enumerate([('btn_take','Take'),('btn_take_pressed','Take'),('btn_second','Leave'),('btn_second_pressed','Leave'),('btn_disabled','Take')]):
    b=button(P+f'B/{nme}.png',52,18,l,FT(10),(87,114,119,255) if 'disabled' in nme else (235,237,233,255)); b=b.resize((156,54),Image.NEAREST)
    W.alpha_composite(b,(x,196+(i//3)*60)); x+=170
    if i==2: x=8
for i,nm in enumerate(['close','close_pressed']):
    c=Image.open(P+f'B/{nm}.png').convert('RGBA'); c=c.resize((c.width*3,c.height*3),Image.NEAREST); W.alpha_composite(c,(8+i*44,330))
W.convert('RGB').save('docs/art/boards/popup-iron-set.png')
