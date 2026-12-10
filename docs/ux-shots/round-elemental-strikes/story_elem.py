from PIL import Image, ImageDraw, ImageFont
import math, random
R='/home/user/NarrativeApp/assets/visuals/'
INK=(9,10,20);BG=(16,20,31);GND=(32,46,55);SLATE=(57,74,80)
def hx(v): return ((v>>16)&255,(v>>8)&255,v&255)
RAMP={'Fire':[0xFFE9A0,0xF08A2A,0xC4421C,0x5A1A14],'Water':[0xE0F4FF,0x5AA6E0,0x2A62A8,0x14305A],'Ice':[0xF4FCFF,0xA8D8F0,0x5A8AB0,0x2A4A6A],'Electricity':[0xF4F8FF,0x8AB4FF,0x3A5ADC,0x1A2A5A],'Earth':[0xD8C890,0x8A7A4A,0x5A4A2A,0x2A2418],'Wind':[0xF4FFF4,0xA8D8B0,0x5A8A6A,0x2A4A3A],'Light':[0xFFFBE8,0xF4D870,0xC8A030,0x5A4A1A],'Void':[0xD8B8F0,0x7A3AA8,0x3A1A5A,0x14081E]}
RAMP={k:[hx(c) for c in v] for k,v in RAMP.items()}
hero=Image.open(R+'heroes/anim/human_warrior_idle_east.png').crop((0,0,48,48)).convert('RGBA')
rogue=Image.open(R+'heroes/anim/human_rogue_idle_east.png').crop((0,0,48,48)).convert('RGBA')
foe=Image.open(R+'fighters/inquisition_penitent_idle_west.png').convert('RGBA')
W,H=96,72
def tint(im,col,k):
    a=im.split()[3]; w=Image.new('RGBA',im.size,col+(255,)); w.putalpha(a)
    return Image.blend(im,w,k) if k<1 else w
def stroke(d,p0,p1,w,core,edge):
    (x0,y0),(x1,y1)=p0,p1
    dx,dy=x1-x0,y1-y0; L=math.hypot(dx,dy); nx,ny=-dy/L,dx/L
    def pt(k,s): return (x0+dx*k+nx*w/2*s, y0+dy*k+ny*w/2*s)
    def poly(wd,col):
        k=wd/w
        pts=[(x0,y0),pt(.2,.55*k),pt(.5,k),pt(.8,.55*k),(x1,y1),pt(.8,-.55*k),pt(.5,-k),pt(.2,-.55*k)]
        d.polygon(pts,fill=col)
    poly(w+2,edge); poly(w,core)
def sq(d,pts,col,s=1):
    for x,y in pts: d.rectangle([x,y,x+s,y+s],fill=col)
def panel(hx_=8,flash=None,fxfn=None,shake=(0,0),who=hero,foe_tint=None):
    im=Image.new('RGBA',(W,H),BG+(255,)); d=ImageDraw.Draw(im)
    d.rectangle([0,60,W,H],fill=GND); d.line([0,60,W,60],fill=SLATE)
    im.alpha_composite(who,(hx_,14))
    f=foe
    if flash: f=tint(foe,flash,1)
    if foe_tint: f=tint(foe,foe_tint[0],foe_tint[1])
    im.alpha_composite(f,(46+shake[0],14+shake[1]))
    if fxfn: fxfn(ImageDraw.Draw(im))
    return im
rows=[]
D1=((46,22),(78,54)); D2=((78,22),(46,54))
def zig(d,pts,col,seed=1,amp=3):
    random.seed(seed); out=[]
    for (x,y) in pts: out.append((x+random.randint(-amp,amp),y+random.randint(-amp,amp)))
    d.line(out,fill=col)
# ---- Fire
r=RAMP['Fire']
def fire2(d):
    stroke(d,*D1,5,r[0],r[1])
    sq(d,[(50,24),(54,29),(58,34),(62,40),(66,45)],r[2],2); sq(d,[(52,22),(60,32)],r[1],2)
def fire3(d):
    stroke(d,*D1,5,r[0],r[1]); sq(d,[(50,24),(54,29),(58,34),(62,40),(66,45),(70,50)],r[2],2)
    sq(d,[(64,30),(72,34),(60,48),(76,42)],r[1],2)
def fire4(d): sq(d,[(62,40),(70,46),(66,54),(74,50),(58,52)],r[1]); sq(d,[(64,48),(72,54)],r[2])
rows.append(('Fire  flame trail along the blade, embers fall',[panel(2),(panel(8,fxfn=fire2)),panel(8,flash=r[0],fxfn=fire3,shake=(2,0)),panel(8,fxfn=fire4)],['lean in','blade with flame trail','contact: flash, embers','embers fall']))
# ---- Ice
r=RAMP['Ice']
def ice2(d): stroke(d,*D1,5,r[0],r[1]); d.line([46,22,78,54],fill=r[0])
def ice3(d):
    stroke(d,*D1,5,r[0],r[1])
    for (x,y,dx,dy) in [(64,36,-9,-8),(64,36,9,-6),(64,36,12,6),(64,36,-4,10),(64,36,0,-12)]:
        d.polygon([(x,y),(x+dx,y+dy),(x+dx//2+dy//3,y+dy//2-dx//3)],fill=r[1],outline=r[0])
def ice4(d):
    sq(d,[(60,50),(66,54),(72,52),(56,54)],r[1],2); d.line([56,57,76,57],fill=r[2])
rows.append(('Ice  frost-white edge, shards burst, a brief frozen hold',[panel(2),panel(8,fxfn=ice2),panel(8,fxfn=ice3,foe_tint=(r[1],.55)),panel(8,fxfn=ice4,foe_tint=(r[2],.3))],['lean in','frost-white cut','shards burst, foe frozen (hold)','shards on the ground']))
# ---- Electricity
r=RAMP['Electricity']
def el2(d):
    stroke(d,*D1,3,r[0],r[2])
    zig(d,[(46,22),(52,27),(58,33),(64,38),(70,46),(78,54)],r[1],3,3)
def el3(d):
    stroke(d,*D1,3,r[0],r[2]); zig(d,[(46,22),(52,27),(58,33),(64,38),(70,46),(78,54)],r[1],5,3)
    zig(d,[(64,38),(66,46),(62,52),(66,58)],r[0],9,2); zig(d,[(64,38),(72,42),(76,50),(80,58)],r[1],7,2)
def el4(d): zig(d,[(60,58),(66,59),(72,58),(78,59)],r[1],4,1); sq(d,[(66,56),(72,55)],r[0])
rows.append(('Electricity  jagged spark line along the cut, crackle jumps to the ground',[panel(2),panel(8,fxfn=el2),panel(8,flash=r[0],fxfn=el3,shake=(2,0)),panel(8,fxfn=el4)],['lean in','jagged cut','crackle jumps to the ground','sparks on the floor']))
# ---- Earth
r=RAMP['Earth']
def ea2(d): stroke(d,(62,4),(62,58),9,r[0],r[1])
def ea3(d):
    stroke(d,(62,4),(62,58),9,r[0],r[1])
    d.line([50,60,58,63],fill=r[3]); d.line([58,63,66,60],fill=r[3]); d.line([66,60,78,64],fill=r[3]); d.line([62,60,62,66],fill=r[3])
    sq(d,[(52,50),(74,48),(56,40),(78,38),(48,56),(80,54)],r[1],3); sq(d,[(58,46),(72,44)],r[0],2)
def ea4(d):
    d.line([50,60,58,63],fill=r[2]); d.line([58,63,66,60],fill=r[2]); d.line([66,60,78,64],fill=r[2]); sq(d,[(52,56),(74,57),(60,58),(80,59)],r[2],3)
rows.append(('Earth  rock chips and a ground crack, heavier (vertical heavy)',[panel(2),panel(8,fxfn=ea2),panel(8,flash=r[0],fxfn=ea3,shake=(0,2)),panel(8,fxfn=ea4)],['wind-up','heavy stroke from above','chips fly, ground cracks, nudge down','rubble stays a moment']))
# ---- Wind
r=RAMP['Wind']
def wi2(d): stroke(d,*D1,3,r[0],r[1]); stroke(d,(44,28),(74,58),2,r[2],r[3])
def wi3(d):
    stroke(d,*D1,3,r[0],r[1]); stroke(d,(44,28),(74,58),2,r[2],r[3]); stroke(d,(48,16),(80,48),2,r[2],r[3])
    sq(d,[(64,36),(70,38),(78,40),(84,44)],r[0])
def wi4(d):
    for i,(x,y) in enumerate([(54,56),(60,57),(66,56),(72,57),(78,56),(84,57)]): sq(d,[(x,y)],r[1],2)
    d.line([52,52,86,52],fill=r[2])
rows.append(('Wind  thin double after-image, a gust that pushes dust',[panel(2),panel(8,fxfn=wi2),panel(8,flash=r[0],fxfn=wi3,shake=(2,0)),panel(8,fxfn=wi4)],['lean in','cut with its after-image','after-images, gust pushes','dust streaks away']))
# ---- Water
r=RAMP['Water']
def arc(d,cx,cy,rad,a0,a1,col,w=1):
    pts=[(cx+rad*math.cos(math.radians(a)),cy+rad*math.sin(math.radians(a))) for a in range(a0,a1,6)]
    for i in range(len(pts)-1): d.line([pts[i],pts[i+1]],fill=col,width=w)
def wa2(d): arc(d,60,36,26,200,330,r[1],4); arc(d,60,36,26,200,330,r[0],2)
def wa3(d):
    arc(d,60,36,26,200,350,r[1],5); arc(d,60,36,26,200,350,r[0],2); arc(d,60,36,18,230,330,r[2],2)
    sq(d,[(80,30),(84,38),(78,22),(40,40),(46,26),(70,14)],r[0],2)
def wa4(d): sq(d,[(66,50),(72,54),(60,56),(76,56),(54,52)],r[1],2); d.line([54,59,78,59],fill=r[2])
rows.append(('Water  a curling splash arc',[panel(2),panel(8,fxfn=wa2),panel(8,flash=r[0],fxfn=wa3,shake=(2,0)),panel(8,fxfn=wa4)],['lean in','splash arc curls','arc breaks into drops','puddle ripples']))
# ---- Light
r=RAMP['Light']
def li2(d): stroke(d,*D1,4,r[0],r[1])
def li3(d):
    stroke(d,*D1,4,r[0],r[1]); cx,cy=64,38
    d.line([cx-12,cy,cx+12,cy],fill=r[0],width=2); d.line([cx,cy-12,cx,cy+12],fill=r[0],width=2)
    d.line([cx-6,cy,cx+6,cy],fill=r[1],width=4); d.line([cx,cy-6,cx,cy+6],fill=r[1],width=4)
def li4(d): sq(d,[(62,36),(68,44)],r[1]); d.line([64,38,64,42],fill=r[0])
rows.append(('Light  a bright gold line and a short cross-shaped flare',[panel(2),panel(8,fxfn=li2),panel(8,flash=r[0],fxfn=li3,shake=(2,0)),panel(8,fxfn=li4)],['lean in','bright gold line','cross flare at the hit','fades']))
# ---- Void
r=RAMP['Void']
def vo2(d): stroke(d,*D1,5,r[1],r[3]); d.line([46,22,78,54],fill=r[0])
def vo3(d):
    stroke(d,*D1,5,r[1],r[3])
    for rad,col in [(22,r[2]),(15,r[1]),(8,r[0])]:
        d.ellipse([64-rad,38-rad,64+rad,38+rad],outline=col)
    sq(d,[(60,34),(66,40)],r[0],2)
def vo4(d): d.ellipse([60,34,68,42],outline=r[1]); sq(d,[(63,37)],r[0],2)
rows.append(('Void  a dark purple cut, a ripple that pulls inward',[panel(2),panel(8,fxfn=vo2),panel(8,flash=r[1],fxfn=vo3,shake=(-2,0)),panel(8,fxfn=vo4,foe_tint=(r[2],.3))],['lean in','dark cut','ripple pulls inward','closes']))
# ---- Rogue size: Wind gale cut
r=RAMP['Wind']
def rw(d,k):
    for i in range(k):
        back=i%2==1; y=[-4,3,-1][i]
        a=(64+(7 if back else -7),38+y-9); b=(64+(-7 if back else 7),38+y+9)
        stroke(d,a,b,2,r[0],r[1]); stroke(d,(a[0]-2,a[1]+3),(b[0]-2,b[1]+3),1,r[2],r[3])
rows.append(('Wind, rogue size (gale cut: 3 small hits, small numbers)',[panel(4,who=rogue),panel(10,fxfn=lambda d:rw(d,1),who=rogue),panel(10,fxfn=lambda d:rw(d,2),who=rogue,flash=r[0]),panel(10,fxfn=lambda d:(rw(d,3),sq(d,[(70,54),(76,55),(82,54)],r[1],2)),who=rogue)],['quick step','flick one + after-image','flick two','flick three, dust pushed']))
S=3;PAD=12
font=ImageFont.load_default(size=15);small=ImageFont.load_default(size=12)
cw=W*S;ch=H*S
out=Image.new('RGB',(4*cw+5*PAD,len(rows)*(ch+54)+PAD+30),(9,10,20))
d=ImageDraw.Draw(out)
d.text((PAD,6),'Elemental sword strikes: the straight cut in each element (storyboard in code, element ramps of painted_fx.dart, 0 gens)',fill=(199,207,204),font=font)
y=30
for title,fr,caps in rows:
    d.text((PAD,y),title,fill=(242,193,78),font=font); y+=22
    for i,im in enumerate(fr):
        x=PAD+i*(cw+PAD)
        out.paste(im.resize((cw,ch),Image.NEAREST).convert('RGB'),(x,y))
        d.text((x,y+ch+2),caps[i],fill=(168,181,178),font=small)
    y+=ch+32
out.save('/tmp/sb/storyboard_elements.png');print(out.size)
