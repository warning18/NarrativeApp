from PIL import Image, ImageDraw, ImageFont, ImageChops
import math
R='/home/user/NarrativeApp/assets/visuals/'
INK=(9,10,20);BG=(16,20,31);GND=(32,46,55)
CORE=(255,246,224);GOLD=(242,193,78);ORG=(222,158,65);RED=(207,87,60);DRED=(165,48,48);WHITE=(235,237,233);SLATE=(57,74,80)
hero=Image.open(R+'heroes/anim/human_warrior_idle_east.png').crop((0,0,48,48)).convert('RGBA')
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
# (a) basic strike
def a2(d): stroke(d,(48,24),(78,56),4,CORE,GOLD)
def a3(d): stroke(d,(48,24),(78,56),4,CORE,GOLD); sparks(d,[(66,30),(74,40),(58,52)],CORE)
def a4(d): sparks(d,[(70,34),(62,50)],GOLD)
rows.append(('A  Basic strike: one straight stroke',[
 (panel(hx=2),'1  lean in'),
 (panel(hx=8,fxfn=a2),'2  one thick cut'),
 (panel(hx=8,flash=True,fxfn=a3,shake=(2,0)),'3  hit-stop 60ms, flash, nudge 2px'),
 (panel(hx=6,fxfn=a4),'4  gone, 2 sparks')]))
# (b) heavy blow
def b2(d): stroke(d,(44,16),(82,58),8,CORE,ORG)
def b3(d):
    stroke(d,(44,16),(82,58),8,CORE,ORG)
    d.line([44,60,58,63],fill=WHITE); d.line([58,63,70,61],fill=WHITE); d.line([70,61,84,64],fill=WHITE)
    sparks(d,[(64,26),(78,34),(70,52),(56,46)],GOLD)
def b4(d): d.line([52,60,62,63],fill=SLATE); sparks(d,[(66,56),(72,58),(60,57)],SLATE)
rows.append(('B  Heavy blow: one fat stroke, then a crack',[
 (panel(hx=-2),'1  wind-up, back a step'),
 (panel(hx=10,fxfn=b2),'2  heavy cut, 8px wide'),
 (panel(hx=10,flash=True,fxfn=b3,shake=(3,1)),'3  hit-stop 90ms, ground crack, nudge 4px'),
 (panel(hx=8,fxfn=b4),'4  dust, gone')]))
# (c) 3-hit combo
def c1(d): stroke(d,(46,22),(76,52),4,CORE,GOLD)
def c2(d): stroke(d,(46,22),(76,52),3,SLATE,INK); stroke(d,(78,22),(48,52),4,CORE,GOLD)
def c3(d):
    stroke(d,(40,38),(86,38),9,CORE,RED); sparks(d,[(62,26),(76,30),(70,48),(54,46),(82,44)],GOLD)
def c4(d): sparks(d,[(66,34),(74,48)],ORG)
rows.append(('C  Three-hit combo: cut, cut, heavy finisher',[
 (panel(hx=8,fxfn=c1,shake=(1,0)),'1  cut  (dmg 3)'),
 (panel(hx=8,fxfn=c2,shake=(-1,0)),'2  cut back  (dmg 3)'),
 (panel(hx=12,flash=True,fxfn=c3,shake=(4,0)),'3  finisher, last hit biggest  (dmg 9)'),
 (panel(hx=8,fxfn=c4),'4  gone')]))
# (d) whirl as straight cuts
def d1(d): stroke(d,(40,38),(86,38),4,CORE,GOLD)
def d2(d): stroke(d,(40,38),(86,38),3,SLATE,INK); stroke(d,(46,18),(80,58),4,CORE,GOLD)
def d3(d):
    stroke(d,(40,38),(86,38),3,SLATE,INK); stroke(d,(46,18),(80,58),3,SLATE,INK); stroke(d,(80,18),(46,58),5,CORE,GOLD)
    sparks(d,[(64,22),(76,34),(56,50),(68,56)],CORE)
def d4(d): sparks(d,[(62,30),(74,44)],GOLD)
rows.append(('D  Whirlwind: three straight cuts through the foe',[
 (panel(hx=8,fxfn=d1),'1  cut across'),
 (panel(hx=8,fxfn=d2),'2  cut on the slant'),
 (panel(hx=8,flash=True,fxfn=d3,shake=(3,0)),'3  third cut, hit-stop 70ms'),
 (panel(hx=6,fxfn=d4),'4  gone')]))
S=3;PAD=12
font=ImageFont.load_default(size=15); small=ImageFont.load_default(size=12)
cw=W*S;ch=H*S
out=Image.new('RGB',(4*cw+5*PAD,len(rows)*(ch+54)+PAD+30),(9,10,20))
d=ImageDraw.Draw(out)
d.text((PAD,6),'Warrior / strike skills: straight, heavy, simple (storyboard, drawn in code, Apollo palette, 0 gens)',fill=(199,207,204),font=font)
y=30
for title,fr in rows:
    d.text((PAD,y),title,fill=(242,193,78),font=font); y+=22
    for i,(im,cap) in enumerate(fr):
        x=PAD+i*(cw+PAD)
        out.paste(im.resize((cw,ch),Image.NEAREST).convert('RGB'),(x,y))
        d.text((x,y+ch+2),cap,fill=(168,181,178),font=small)
    y+=ch+32
out.save('/tmp/sb/storyboard.png');print(out.size)
