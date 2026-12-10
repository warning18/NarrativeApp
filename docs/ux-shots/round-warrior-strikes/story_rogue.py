from PIL import Image, ImageDraw, ImageFont, ImageChops
import math
R='/home/user/NarrativeApp/assets/visuals/'
INK=(9,10,20);BG=(16,20,31);GND=(32,46,55)
CORE=(255,246,224);GOLD=(242,193,78);ORG=(222,158,65);RED=(207,87,60);DRED=(165,48,48);WHITE=(235,237,233);SLATE=(57,74,80)
hero=Image.open(R+'heroes/anim/human_rogue_idle_east.png').crop((0,0,48,48)).convert('RGBA')
foe=Image.open(R+'fighters/inquisition_penitent_idle_west.png').convert('RGBA')
W,H=96,72
def white(im):
    a=im.split()[3]; w=Image.new('RGBA',im.size,CORE+(255,)); w.putalpha(a); return w
def stroke(d,p0,p1,w,core,edge,taper=True):
    (x0,y0),(x1,y1)=p0,p1
    dx,dy=x1-x0,y1-y0; L=math.hypot(dx,dy); nx,ny=-dy/L,dx/L
    def poly(wd,col):
        # tapered straight blade: pointed ends, thick middle
        mx,my=(x0+x1)/2,(y0+y1)/2
        pts=[(x0,y0),(mx+nx*wd/2,my+ny*wd/2),(x1,y1),(mx-nx*wd/2,my-ny*wd/2)]
        d.polygon(pts,fill=col)
    poly(w+2,edge); poly(w,core)
def sparks(d,pts,col):
    for x,y in pts: d.rectangle([x,y,x+1,y+1],fill=col)
def panel(hx=4,fx=46,flash=False,fxfn=None,shake=(0,0),ground=True):
    im=Image.new('RGBA',(W,H),BG+(255,)); d=ImageDraw.Draw(im)
    if ground: d.rectangle([0,60,W,H],fill=GND); d.line([0,60,W,60],fill=SLATE)
    im.alpha_composite(hero,(hx,14)); 
    f=white(foe) if flash else foe
    im.alpha_composite(f,(fx+shake[0],14+shake[1]))
    if fxfn: fxfn(ImageDraw.Draw(im))
    return im
def label(t,sub=''): return (t,sub)
rows=[]
def thin(d,p0,p1,col=CORE,edge=SLATE): stroke(d,p0,p1,2,col,edge)
# (E) rogue slash: double flick
def e1(d): thin(d,(46,24),(80,50),CORE,GOLD)
def e2(d): thin(d,(46,24),(80,50),SLATE,INK); thin(d,(80,26),(46,52),CORE,GOLD)
def e3(d): thin(d,(46,24),(80,50),SLATE,INK); thin(d,(80,26),(46,52),CORE,GOLD); sparks(d,[(62,36),(66,40)],CORE)
def e4(d): sparks(d,[(64,38)],GOLD)
rows.append(('E  Rogue slash: two thin crossing flicks, fast and sharp',[
 (panel(hx=6),'1  quick step in'),
 (panel(hx=12,fxfn=e1),'2  flick one (thin, 2px)'),
 (panel(hx=12,fxfn=e2),'3  flick two crosses it, 40ms hit-stop, no shake'),
 (panel(hx=8,fxfn=e4),'4  gone, one spark')]))
# (F) rogue thrust combo: single stab lines
def f1(d): d.line([40,40,70,40],fill=CORE); d.line([40,41,70,41],fill=GOLD); d.rectangle([70,38,72,42],fill=CORE)
def f2(d): d.line([40,38,70,38],fill=CORE); d.line([40,39,70,39],fill=GOLD); d.rectangle([70,36,72,40],fill=CORE)
def f3(d): d.line([40,44,74,44],fill=CORE); d.line([40,45,74,45],fill=GOLD); d.line([40,43,74,43],fill=GOLD); d.rectangle([74,41,77,47],fill=CORE); sparks(d,[(80,40),(82,48)],CORE)
rows.append(('F  Rogue thrust: a single straight stab, chained 2-3 times at x1.4+',[
 (panel(hx=14,fxfn=f1),'1  stab  (dmg 2)'),
 (panel(hx=16,fxfn=f2),'2  stab  (dmg 2)'),
 (panel(hx=18,flash=True,fxfn=f3,shake=(1,0)),'3  deep stab, last biggest  (dmg 5), 40ms'),
 (panel(hx=10),'4  back to guard')]))
S=3;PAD=12
font=ImageFont.load_default(size=15); small=ImageFont.load_default(size=12)
cw=W*S;ch=H*S
out=Image.new('RGB',(4*cw+5*PAD,len(rows)*(ch+54)+PAD+30),(9,10,20))
d=ImageDraw.Draw(out)
d.text((PAD,6),'Rogue: thin, fast and sharp (storyboard, drawn in code, Apollo palette, 0 gens)',fill=(199,207,204),font=font)
y=30
for title,fr in rows:
    d.text((PAD,y),title,fill=(242,193,78),font=font); y+=22
    for i,(im,cap) in enumerate(fr):
        x=PAD+i*(cw+PAD)
        out.paste(im.resize((cw,ch),Image.NEAREST).convert('RGB'),(x,y))
        d.text((x,y+ch+2),cap,fill=(168,181,178),font=small)
    y+=ch+32
out.save('/tmp/sb/storyboard_rogue.png');print(out.size)
