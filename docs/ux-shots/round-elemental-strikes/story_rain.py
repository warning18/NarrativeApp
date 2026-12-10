from PIL import Image, ImageDraw, ImageFont
import math
R='/home/user/NarrativeApp/assets/visuals/'
def hx(v): return ((v>>16)&255,(v>>8)&255,v&255)
L=[hx(c) for c in (0xFFFBE8,0xF4D870,0xC8A030,0x5A4A1A)]
BG=(16,20,31);GND=(32,46,55);SLATE=(57,74,80);INK=(9,10,20)
hero=Image.open(R+'heroes/anim/human_cleric_idle_east.png').crop((0,0,48,48)).convert('RGBA')
foe=Image.open(R+'fighters/inquisition_penitent_idle_west.png').convert('RGBA')
W,H=160,100
FOES=[62,92,122]   # left edges of three foes
GY=82              # ground line
def white(im,k=1):
    a=im.split()[3]; w=Image.new('RGBA',im.size,L[0]+(255,)); w.putalpha(a); return Image.blend(im,w,k)
def sword(d,cx,tip_y,h=44,w=5,glow=True,col=None):
    # point-down sword: tip at (cx,tip_y), crossguard near the top
    top=tip_y-h
    if glow:
        d.polygon([(cx-w//2-2,top+6),(cx+w//2+2,top+6),(cx+1,tip_y+2),(cx-1,tip_y+2)],fill=L[2])
    d.polygon([(cx-w//2,top+6),(cx+w//2,top+6),(cx,tip_y)],fill=col or L[0])
    d.line([cx,top+8,cx,tip_y-4],fill=L[1])
    d.rectangle([cx-w,top+3,cx+w,top+5],fill=L[1]); d.rectangle([cx-1,top-3,cx+1,top+2],fill=L[2])
def cross(d,cx,cy,r=8):
    d.line([cx-r,cy,cx+r,cy],fill=L[0],width=2); d.line([cx,cy-r,cx,cy+r],fill=L[0],width=2)
    d.line([cx-r//2,cy,cx+r//2,cy],fill=L[1],width=4); d.line([cx,cy-r//2,cx,cy+r//2],fill=L[1],width=4)
def crack(d,cx):
    d.line([cx-9,GY,cx-3,GY+3],fill=L[3]); d.line([cx-3,GY+3,cx+3,GY],fill=L[3]); d.line([cx+3,GY,cx+10,GY+3],fill=L[3])
def sq(d,pts,col,s=1):
    for x,y in pts: d.rectangle([x,y,x+s,y+s],fill=col)
def scene(dark=0.0,flash=0.0,shake=0,fx=None,hit=()):
    im=Image.new('RGBA',(W,H),BG+(255,)); d=ImageDraw.Draw(im)
    d.rectangle([0,GY-2,W,H],fill=GND); d.line([0,GY-2,W,GY-2],fill=SLATE)
    im.alpha_composite(hero,(4,GY-2-48+4))
    for i,fxp in enumerate(FOES):
        f=white(foe,0.9) if (i in hit) else foe
        im.alpha_composite(f,(fxp,GY-2-48+4+shake))
    if dark>0:
        ov=Image.new('RGBA',(W,H),(9,10,20,int(255*dark))); 
        mask=Image.new('L',(W,H),0); md=ImageDraw.Draw(mask)
        for y in range(0,GY-2): md.line([0,y,W,y],fill=int(255*dark*(1-y/(GY))))
        im=Image.composite(Image.alpha_composite(im,Image.new('RGBA',(W,H),(9,10,20,255))),im,mask)
    d=ImageDraw.Draw(im)
    if fx: fx(d)
    if flash>0:
        ov=Image.new('RGBA',(W,H),L[0]+(int(255*flash),)); im=Image.alpha_composite(im,ov)
    return im
SW=[(52,0),(70,6),(92,-4),(112,4),(130,-6),(76,-12)]   # x, height offset (staggered)
BIG=(92,)
def f1(d):
    # six swords appear point-down above the foes, staggered heights, glints
    for x,t in [(66,40),(80,32),(96,42),(110,32),(124,40),(88,24)]: sword(d,x,t)
    sq(d,[(66,8),(110,4),(96,14)],L[0],2)
def f2(d):
    # first swords falling (streaks), others hovering
    sword(d,66,62); d.line([66,2,66,14],fill=L[1]); sword(d,96,54); d.line([96,0,96,6],fill=L[1])
    for x,t in [(80,32),(110,32),(124,40),(88,24)]: sword(d,x,t)
def f3(d):
    for x in (66,96,124):
        sword(d,x,GY+2); cross(d,x,GY-30,6); crack(d,x)
    for x,t in [(80,40),(110,40)]: sword(d,x,t)
    sq(d,[(70,46),(100,50),(128,44)],L[0],2)
def f4(d):
    for x in (66,96,124): sword(d,x,GY+2,col=L[1]); crack(d,x)
    sword(d,92,60,h=62,w=9)          # the big one, falling dead centre
def f5(d):
    for x in (66,96,124): sword(d,x,GY+2,col=L[1])
    sword(d,92,GY+3,h=62,w=9); cross(d,92,GY-38,16); 
    for dx in (-26,-14,0,14,26): d.line([92+dx,GY,92+dx+(dx//3),GY+4],fill=L[3])
    sq(d,[(70,40),(110,36),(60,52),(126,56),(84,30),(100,28)],L[0],3)
def f6(d):
    # planted swords fade up as motes; the dawn mends the hero
    for i,x in enumerate((66,96,124,92)):
        for k in range(6): sq(d,[(x-3+(k%3)*3,GY-8-k*7-(i*2))],L[1+(k%2)],2)
    sq(d,[(14,46),(22,40),(30,50),(10,56),(26,60)],L[0],2); sq(d,[(18,52),(24,46)],L[1],2)
frames=[
 (scene(dark=0.5,fx=f1),'1  the sky darkens, six swords of light hang point-down'),
 (scene(dark=0.5,fx=f2),'2  they fall one after another'),
 (scene(dark=0.4,fx=f3,hit=(0,1,2),shake=1),'3  each stabs at a foe: flash, cross flare, crack, own number'),
 (scene(dark=0.4,fx=f4),'4  the last and biggest falls dead centre'),
 (scene(dark=0.1,flash=0.55,shake=3,fx=f5,hit=(1,)),'5  it lands: hit-stop, white flash, nudge, big flare'),
 (scene(dark=0.0,fx=f6),'6  swords fade up as motes; the dawn mends the cleric'),
]
S=2;PAD=12
font=ImageFont.load_default(size=15);small=ImageFont.load_default(size=12)
cw,ch=W*S,H*S
out=Image.new('RGB',(3*cw+4*PAD,2*(ch+34)+PAD+56),(9,10,20))
d=ImageDraw.Draw(out)
d.text((PAD,6),'wrath_of_dawn (legendary, x1.6, Holy Light + Smite): a rain of swords of light  (storyboard in code, 0 gens)',fill=(199,207,204),font=font)
d.text((PAD,26),'Numbers: one small number per sword that strikes a foe, summing exactly to the damage dealt (splitDamage); the same sword count converges on one lone target.',fill=(168,181,178),font=small)
for i,(im,cap) in enumerate(frames):
    c,r=i%3,i//3
    x=PAD+c*(cw+PAD); y=50+r*(ch+34)
    out.paste(im.resize((cw,ch),Image.NEAREST).convert('RGB'),(x,y))
    d.text((x,y+ch+3),cap,fill=(242,193,78) if i in(0,4) else (168,181,178),font=small)
out.save('/tmp/sb/storyboard_rain.png');print(out.size)
