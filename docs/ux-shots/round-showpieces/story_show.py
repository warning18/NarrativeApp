from PIL import Image, ImageDraw, ImageFont
import math, random
R='/home/user/NarrativeApp/assets/visuals/'
def hx(v): return ((v>>16)&255,(v>>8)&255,v&255)
BG=(16,20,31);GND=(32,46,55);SLATE=(57,74,80);INK=(9,10,20)
BONE=hx(0xE7D5B3);BONE2=hx(0xC09473);BONE3=hx(0x7A4841)
VOID=[hx(c) for c in (0xD8B8F0,0xC65197,0x7A367B,0x402751)]
SPEC=[hx(c) for c in (0xEBEDE9,0xA4DDDB,0x73BED3,0x4F8FBA)]
ELEC=[hx(c) for c in (0xF4F8FF,0x8AB4FF,0x3A5ADC,0x1A2A5A)]
GRN=[hx(c) for c in (0xD0DA91,0xA8CA58,0x75A743,0x468232)]
ICE=[hx(c) for c in (0xF4FCFF,0xA8D8F0,0x5A8AB0,0x2A4A6A)]
hero=Image.open(R+'heroes/anim/human_warrior_idle_east.png').crop((0,0,48,48)).convert('RGBA')
foe=Image.open(R+'fighters/inquisition_penitent_idle_west.png').convert('RGBA')
W,H=140,84;GY=66;FOES=[50,78,106]
def tint(im,col,k):
    a=im.split()[3]; w=Image.new('RGBA',im.size,col+(255,)); w.putalpha(a); return Image.blend(im,w,k)
def scene(fx_back=None,fx_front=None,foe_tint=None,foe_dy=(0,0,0),crop_sink=None,dark=0,hero_dx=0):
    im=Image.new('RGBA',(W,H),BG+(255,)); d=ImageDraw.Draw(im)
    d.rectangle([0,GY-2,W,H],fill=GND); d.line([0,GY-2,W,GY-2],fill=SLATE)
    if fx_back: fx_back(d)
    im.alpha_composite(hero,(2+hero_dx,GY-46))
    for i,x in enumerate(FOES):
        f=foe if not foe_tint else tint(foe,foe_tint[0],foe_tint[1])
        if crop_sink and i==1:
            sink=crop_sink; f=f.crop((0,0,48,48-sink)); im.alpha_composite(f,(x,GY-46+sink))
        else:
            im.alpha_composite(f,(x,GY-46+foe_dy[i]))
    if dark:
        ov=Image.new('RGBA',(W,H),(9,10,20,int(255*dark))); im=Image.alpha_composite(im,ov)
    d=ImageDraw.Draw(im)
    if fx_front: fx_front(d)
    return im
def sq(d,pts,col,s=1):
    for x,y in pts: d.rectangle([x,y,x+s,y+s],fill=col)
def skull(d,x,y,r=3):
    d.ellipse([x-r,y-r,x+r,y+r],fill=BONE); d.rectangle([x-r+1,y+r-1,x+r-1,y+r+1],fill=BONE2)
    d.point([(x-1,y-1),(x+1,y-1)],fill=INK)
def arm(d,x,y,h):
    d.line([x,y,x,y-h],fill=BONE,width=1); d.line([x+1,y,x+1,y-h],fill=BONE2)
    for k in (-2,0,2): d.line([x,y-h,x+k,y-h-3],fill=BONE)
def crackline(d,x0,x1,col):
    pts=[(x0,GY),(x0+4,GY+3),(x0+8,GY),(x0+12,GY+3),(x1,GY)]
    d.line(pts,fill=col)
rows=[]
# 1 skeleton mound
def sk1(d): crackline(d,60,96,VOID[1]); d.line([62,GY+2,94,GY+2],fill=VOID[2])
def sk2(d):
    crackline(d,56,100,VOID[1])
    for x,h in [(70,14),(80,22),(90,16),(62,8),(98,10)]: arm(d,x,GY,h)
    for x,y in [(74,GY-18),(88,GY-12)]: skull(d,x,y)
def sk3b(d):
    pass
def sk3(d):
    # the mound: heap of bones and skulls round the foe's waist, arms grabbing
    d.polygon([(60,GY),(70,GY-14),(86,GY-18),(98,GY-12),(106,GY)],fill=BONE3)
    for x,y in [(66,GY-6),(76,GY-12),(88,GY-14),(98,GY-6),(82,GY-6),(72,GY-4)]: skull(d,x,y)
    for x,y in [(64,GY-8),(100,GY-9),(80,GY-16),(92,GY-10)]: arm(d,x,y,8)
    sq(d,[(70,GY-16),(90,GY-20),(60,GY-4)],VOID[1],2)
def sk4(d):
    sq(d,[(58,GY-1),(64,GY-2),(70,GY-1),(76,GY-3),(84,GY-1),(90,GY-2),(98,GY-1),(104,GY-2)],BONE,2); sq(d,[(66,GY-1),(80,GY-1),(94,GY-1)],BONE2,2)
    sq(d,[(60,GY-8),(74,GY-12),(90,GY-9),(100,GY-14)],VOID[2],3)
rows.append(('Skeleton mound  void_blast (Void, epic x1.8)',[scene(fx_back=sk1),scene(fx_back=sk2),scene(fx_front=sk3,crop_sink=16),scene(fx_front=sk4)],['the ground cracks under the foe','arms and skulls claw up','they heap into a mound and drag it down','the pile collapses into the earth'],'PAINTED: bony arm + skull strip, a heaped-mound strip (waist-high), a crack strip'))
# 2 giant hand
def ghand(d,x,y,col,edge,scale=1.0,alpha=1.0):
    s=scale
    # palm, then four thick fingers fanning down-right, curled slightly, and a thumb
    d.polygon([(x,y),(x+24*s,y-4*s),(x+30*s,y+24*s),(x+6*s,y+32*s)],fill=col,outline=edge)
    fingers=[(26,-2,52,16),(28,6,58,26),(28,14,56,36),(26,22,48,44)]
    for fx0,fy0,fx1,fy1 in fingers:
        p0=(x+fx0*s,y+fy0*s); p1=(x+fx1*s,y+fy1*s)
        d.line([p0,p1],fill=edge,width=int(9*s)+2); d.line([p0,p1],fill=col,width=int(9*s))
        d.ellipse([p1[0]-4*s,p1[1]-4*s,p1[0]+4*s,p1[1]+4*s],fill=col,outline=edge)
    d.line([(x+8*s,y+30*s),(x+22*s,y+46*s)],fill=edge,width=int(8*s)+2); d.line([(x+8*s,y+30*s),(x+22*s,y+46*s)],fill=col,width=int(8*s))
def gh1(d): d.rectangle([0,0,22,GY],fill=(20,28,40)); d.line([14,GY-48,14,GY-54],fill=SPEC[0],width=2)
def gh2(d):
    ghand(d,-6,6,SPEC[2],SPEC[1],1.05)
    d.polygon([(70,2),(74,2),(74,58),(72,62),(70,58)],fill=SPEC[0])  # blade hangs from the grip
    d.rectangle([66,0,78,3],fill=SPEC[1])
def gh3(d):
    d.polygon([(18,34),(70,30),(138,30),(138,40),(70,40),(18,38)],fill=SPEC[0])
    d.polygon([(18,34),(70,29),(138,29),(138,41),(70,41),(18,38)],outline=SPEC[1])
    ghand(d,-8,2,SPEC[2],SPEC[1],1.05)
def gh4(d):
    ghand(d,-8,2,SPEC[3],SPEC[2],1.0)
    d.line([20,36,138,35],fill=SPEC[1]); sq(d,[(60,30),(90,40),(110,32)],SPEC[0],2)
rows.append(('Giant hand slash  warrior_matriarch_reckoning (epic x1.7, the Vigil\'s secret)',[scene(fx_back=gh1,fx_front=None),scene(fx_front=gh2),scene(fx_front=gh3,foe_tint=(SPEC[0],1.0)),scene(fx_front=gh4)],['the hero raises the blade; a shadow grows','a giant spectral hand reaches in, blade overhead','one enormous straight cut across the line, hit-stop','the hand fades, the cut lingers'],'PAINTED: the giant hand (open and gripping), a giant blade'))
# 3 arcane convergence
def zz(d,x,col,w=1,seed=1):
    random.seed(seed); pts=[(x,0)]
    for y in range(8,GY,8): pts.append((x+random.randint(-3,3),y))
    pts.append((x,GY)); d.line(pts,fill=col,width=w)
def ac1(d):
    for x in (64,92,120): d.ellipse([x-3,6,x+3,12],outline=ELEC[1]); sq(d,[(x,8)],ELEC[0],2)
def ac2(d):
    zz(d,64,ELEC[0],3,1); zz(d,64,ELEC[1],1,2); zz(d,92,ELEC[0],3,3); zz(d,92,ELEC[1],1,4)
    d.ellipse([117,6,123,12],outline=ELEC[1])
def ac3(d):
    zz(d,64,ELEC[2],1,1); zz(d,92,ELEC[2],1,3); zz(d,120,ELEC[0],3,5); zz(d,120,ELEC[1],1,6)
    d.line([64,4,92,4],fill=ELEC[0]); d.line([120,4,92,4],fill=ELEC[0]); d.line([64,4,92,GY-30],fill=ELEC[1]); d.line([120,4,92,GY-30],fill=ELEC[1])
def ac4(d):
    zz(d,92,ELEC[0],9,7); zz(d,92,ELEC[1],5,8); zz(d,92,ELEC[2],1,9); d.ellipse([78,GY-8,106,GY+4],outline=ELEC[0]); sq(d,[(60,GY-6),(120,GY-8),(84,20),(100,30)],ELEC[0],2)
rows.append(('Lightning pillars  arcane_convergence (legendary x1.9)',[scene(fx_front=ac1,dark=0.35),scene(fx_front=ac2,dark=0.3,foe_tint=None),scene(fx_front=ac3,dark=0.25),scene(fx_front=ac4,foe_tint=(ELEC[0],1.0))],['the sky darkens, three sparks gather','a pillar strikes each foe in turn','the last strikes; the pillars arc together','they join into one great pillar'],'CODE ONLY (jagged lines, flashes)'))
# 4 serpent
def sn(d,pts,w,col,edge):
    d.line(pts,fill=edge,width=w+2); d.line(pts,fill=col,width=w)
def sp1(d): d.polygon([(70,GY),(76,GY-3),(86,GY-3),(92,GY)],fill=GRN[3]); sq(d,[(66,GY-4),(94,GY-5),(80,GY-8)],GRN[1],2)
def sp2(d): sn(d,[(84,GY),(76,GY-14),(90,GY-28),(80,GY-42),(88,GY-54)],8,GRN[2],GRN[3]); d.ellipse([82,GY-62,96,GY-50],fill=GRN[2],outline=GRN[3])
def sp3(d):
    sn(d,[(84,GY),(76,GY-14),(90,GY-26),(100,GY-40),(92,GY-52),(76,GY-44)],8,GRN[2],GRN[3])
    d.polygon([(76,GY-50),(62,GY-38),(56,GY-34),(60,GY-40),(70,GY-54)],fill=GRN[1],outline=GRN[3])
    d.point([(66,GY-44),(68,GY-46)],fill=INK); d.line([58,GY-37,57,GY-31],fill=GRN[0]); d.line([61,GY-39,61,GY-33],fill=GRN[0])
    sq(d,[(54,GY-26),(60,GY-18),(66,GY-12)],GRN[0],2)
def sp4(d): sq(d,[(60,GY-2),(70,GY-4),(80,GY-2),(90,GY-3)],GRN[1],3); d.polygon([(70,GY),(76,GY-3),(86,GY-3),(92,GY)],fill=GRN[3])
rows.append(('Giant serpent  venomous_ambush (legendary, poison)',[scene(fx_back=sp1),scene(fx_front=sp2),scene(fx_front=sp3,foe_tint=(GRN[1],0.5)),scene(fx_front=sp4)],['the ground swells and cracks, green dust','a giant serpent rises behind the foe','it strikes down, fangs, venom drops','it sinks back, venom pools'],'PAINTED: serpent head with fangs + a body segment strip'))
# 5 reaping scythe
def crescent(d,cx,cy,r,a0,a1,col,wd):
    outer=[(cx+r*math.cos(math.radians(a)),cy+r*math.sin(math.radians(a))) for a in range(a0,a1,8)]
    inner=[(cx+(r-wd)*math.cos(math.radians(a)),cy+(r-wd)*math.sin(math.radians(a))) for a in range(a1-8,a0-8,-8)]
    d.polygon(outer+inner,fill=col)
def rw1(d): crescent(d,40,GY-24,22,200,300,SPEC[2],6); d.line([40,GY-46,22,GY-10],fill=SPEC[1],width=2)
def rw2(d): crescent(d,60,GY-20,46,190,270,SPEC[1],10); crescent(d,60,GY-20,46,190,270,SPEC[0],4)
def rw3(d): crescent(d,60,GY-20,56,200,330,SPEC[2],14); crescent(d,60,GY-20,56,200,330,SPEC[1],8); crescent(d,60,GY-20,56,200,330,SPEC[0],3)
def rw4(d): crescent(d,60,GY-20,56,290,330,SPEC[3],8); sq(d,[(90,30),(110,40),(120,30),(100,50)],SPEC[0],2)
rows.append(('Spectral scythe  warrior_reaping_whirl (epic x1.8)',[scene(fx_front=rw1),scene(fx_front=rw2),scene(fx_front=rw3,foe_tint=(SPEC[0],1.0)),scene(fx_front=rw4)],['a huge scythe of spirit light forms','it begins to sweep','one sweep reaps the whole line','it fades'],'CODE (or PAINTED: one scythe strip, 2 gens)'))
# 6 wolves
def wolf(d,x,y,col,edge,lean=0):
    d.ellipse([x,y,x+20,y+9],fill=col,outline=edge); d.polygon([(x+17,y+1),(x+26,y+3),(x+22,y+9),(x+16,y+7)],fill=col,outline=edge)
    d.polygon([(x+20,y-3),(x+23,y+1),(x+18,y+1)],fill=col); d.point([(x+22,y+3)],fill=INK)
    for lx in (x+3,x+7,x+13,x+16): d.line([lx,y+8,lx+lean,y+14],fill=col)
    d.line([x,y+3,x-7,y-2],fill=col,width=2)
def wo1(d):
    for i in range(3): wolf(d,6+i*4,GY-30+i*10,SPEC[3],SPEC[2])
def wo2(d):
    for i in range(3): wolf(d,30+i*14,GY-34+i*11,SPEC[2],SPEC[1],lean=3)
    d.line([20,GY-30,40,GY-30],fill=SPEC[3])
def wo3(d):
    for i in range(3):
        wolf(d,50+i*28-6,GY-34+i*8,SPEC[1],SPEC[0],lean=2)
    sq(d,[(56,GY-30),(82,GY-30),(110,GY-30)],SPEC[0],3)
def wo4(d): sq(d,[(60,GY-30),(70,GY-24),(86,GY-32),(100,GY-26),(114,GY-34),(120,GY-22)],SPEC[1],2); sq(d,[(76,GY-20),(106,GY-18)],SPEC[0],2)
rows.append(('Spirit wolves  ranger_call_of_the_wilds',[scene(fx_front=wo1),scene(fx_front=wo2),scene(fx_front=wo3,foe_tint=(SPEC[0],1.0)),scene(fx_front=wo4)],['spirit wolves form at the hero\'s side','they charge across the stage','each wolf hits a foe: flash, own number','they dissolve into motes'],'PAINTED: one wolf run-cycle strip (3 gens)'))
# 7 blizzard
def bz(d,k):
    random.seed(4)
    for i in range(40):
        x=random.randint(0,W); y=random.randint(0,GY)
        d.line([x,y,x-6,y+6],fill=ICE[1] if i%2 else ICE[0])
    if k>=1:
        for x in FOES: sq(d,[(x+10,GY-20),(x+30,GY-30)],ICE[0],2)
def bz4(d):
    for x in FOES:
        d.rectangle([x+6,GY-40,x+42,GY],outline=ICE[1]); d.line([x+6,GY-40,x+14,GY-32],fill=ICE[0]); d.line([x+42,GY-40,x+34,GY-32],fill=ICE[0])
    sq(d,[(60,GY-44),(90,GY-46),(118,GY-44)],ICE[0],3)
rows.append(('Blizzard  cleric_winter_hush (legendary, ice)',[scene(fx_front=lambda d:bz(d,0),dark=0.35),scene(fx_front=lambda d:bz(d,1),dark=0.3,foe_tint=(ICE[2],0.25)),scene(fx_front=lambda d:bz(d,1),dark=0.2,foe_tint=(ICE[1],0.55)),scene(fx_front=bz4,foe_tint=(ICE[1],0.6))],['the wind rises, snow streaks in','the whole line turns cold','frost climbs their bodies','frozen in blocks of ice'],'CODE ONLY'))
S=2;PAD=12
font=ImageFont.load_default(size=15);small=ImageFont.load_default(size=12)
cw,ch=W*S,H*S
def sheet(rs,name,head):
    out=Image.new('RGB',(4*cw+5*PAD,len(rs)*(ch+60)+50),(9,10,20)); d=ImageDraw.Draw(out)
    d.text((PAD,6),head,fill=(199,207,204),font=font)
    y=30
    for title,fr,caps,art in rs:
        d.text((PAD,y),title,fill=(242,193,78),font=font); d.text((PAD+cw*2+PAD*2,y+2),art,fill=(115,190,211),font=small); y+=22
        for i,im in enumerate(fr):
            x=PAD+i*(cw+PAD); out.paste(im.resize((cw,ch),Image.NEAREST).convert('RGB'),(x,y)); d.text((x,y+ch+2),caps[i],fill=(168,181,178),font=small)
        y+=ch+34
    out.save(name)
sheet(rows[:3],'/tmp/sb/show_a.png','Showpiece attacks (storyboard in code): the two asked for, then a lightning one')
sheet(rows[3:],'/tmp/sb/show_b.png','Showpiece attacks, more proposals (one idea each)')
