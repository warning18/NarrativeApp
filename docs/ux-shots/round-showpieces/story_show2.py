import math, random
exec(open('/tmp/sb/story_show.py').read().split("S=2;PAD=12")[0])
P=R+'pixel_fx/'
def strip(name,i,size=None,flip=False):
    im=Image.open(P+name+'.png').convert('RGBA'); h=im.height
    if im.width<=h: fr=im
    else:
        n=im.width//h; fr=im.crop((i*h,0,(i+1)*h,h))
    if size: fr=fr.resize((size,size),Image.NEAREST)
    return fr
def put(d,im,cx,cy,base):
    base.alpha_composite(im,(int(cx-im.width/2),int(cy-im.height/2)))
def scene2(layers=None,fx_front=None,foe_tint=None,dark=0,hero_img=None,hero_scale=1.0,hero_dx=0,foe_dy=(0,0,0),edge_red=0,shake=0):
    im=Image.new('RGBA',(W,H),BG+(255,)); d=ImageDraw.Draw(im)
    d.rectangle([0,GY-2,W,H],fill=GND); d.line([0,GY-2,W,GY-2],fill=SLATE)
    h=hero_img or hero
    if hero_scale!=1.0:
        hs=h.resize((int(48*hero_scale),int(48*hero_scale)),Image.NEAREST); im.alpha_composite(hs,(2+hero_dx,GY-46-int(48*(hero_scale-1))))
    else: im.alpha_composite(h,(2+hero_dx,GY-46))
    for i,x in enumerate(FOES):
        f=foe if not foe_tint else tint(foe,foe_tint[0],foe_tint[1])
        im.alpha_composite(f,(x+shake,GY-46+foe_dy[i]))
    if dark: im=Image.alpha_composite(im,Image.new('RGBA',(W,H),(9,10,20,int(255*dark))))
    if edge_red:
        ov=Image.new('RGBA',(W,H),(0,0,0,0)); od=ImageDraw.Draw(ov)
        for k in range(8): od.rectangle([k,k,W-k,H-k],outline=(165,48,48,int(edge_red*255*(1-k/8))))
        im=Image.alpha_composite(im,ov)
    if layers:
        for lay in layers: lay(im)
    d=ImageDraw.Draw(im)
    if fx_front: fx_front(d)
    return im
def L_strip(name,i,cx,cy,size):
    return lambda im: im.alpha_composite(strip(name,i,size),(int(cx-size/2),int(cy-size/2)))
SIL=tint(hero,(20,22,34),1.0)
rows=[]
# S1 meteor shower
def met1(d):
    for x0,y0 in [(10,0),(40,-8),(70,-4)]:
        d.line([x0,y0,x0+34,y0+40],fill=hx(0xDE9E41),width=2); d.line([x0,y0,x0+34,y0+40],fill=hx(0xF2C14E))
        d.ellipse([x0+30,y0+36,x0+38,y0+44],fill=hx(0xFFF6E0),outline=hx(0xCF573C))
rows.append(('Meteor shower  mage_meteor (epic x1.8, Fire)',[scene2(fx_front=met1,dark=0.35),scene2(layers=[L_strip('fx_burst',2,56,GY-18,34),L_strip('fx_burst',3,112,GY-18,34),L_strip('fx_meteor',1,78,GY-60,60)],dark=0.25),scene2(layers=[L_strip('fx_meteor',5,78,GY-22,84)]),scene2(layers=[L_strip('fx_burst',7,78,GY-14,60)],fx_front=lambda d:(d.ellipse([58,GY-5,98,GY+3],outline=hx(0x884B2B)),sq(d,[(60,GY-22),(96,GY-28),(80,GY-34)],hx(0xCF573C),2)))],['streaks of fire cross the sky','small ones strike the outer foes; the big one falls','the big meteor lands dead centre','crater, embers, smoke'],'reuses: fx_meteor, fx_burst. New: streaks, crater ring (code). 0 gens'))
# S2 blazing shadow
def smoke(d,pts,col=(60,62,76)):
    for x,y in pts: d.ellipse([x-5,y-4,x+5,y+4],fill=col)
def bs1(d): smoke(d,[(8,GY-30),(14,GY-24),(20,GY-34),(10,GY-18),(24,GY-22)])
def bs2(d): smoke(d,[(30,GY-12),(46,GY-8),(62,GY-10),(78,GY-8),(94,GY-12),(110,GY-8)],(50,52,66))
rows.append(('Shadow clones  blazing_shadow (legendary x1.8, Fire)',[
 scene2(fx_front=bs1,hero_img=SIL),
 scene2(fx_front=bs2,hero_img=Image.new('RGBA',(48,48),(0,0,0,0)),layers=[lambda im:[im.alpha_composite(SIL,(x+22,GY-46)) for x in FOES]]),
 scene2(layers=[lambda im:[im.alpha_composite(SIL,(x+22,GY-46)) for x in FOES]]+[L_strip('fx_fireball_comet',3,x+10,GY-30,28) for x in FOES],hero_img=Image.new('RGBA',(48,48),(0,0,0,0))),
 scene2(layers=[L_strip('fx_burst',4,x+22,GY-22,40) for x in FOES],fx_front=lambda d:smoke(d,[(8,GY-14),(14,GY-20)],(110,60,40)))],
 ['the mage turns to smoke','smoke runs to the foes; dark clones form','each clone hurls a fireball','three bursts; the mage returns in embers'],'reuses: fx_fireball_comet, fx_burst. New: smoke + clone silhouettes (code). 0 gens'))
# S3 scalding tempest
def wave(d,x0,x1,top,col,foam):
    pts=[(x0,GY)]
    for x in range(x0,x1,6): pts.append((x,top+int(6*math.sin(x/6.0))))
    pts.append((x1,GY)); d.polygon(pts,fill=col)
    for x in range(x0,x1,8): d.rectangle([x,top-2+int(4*math.sin(x/5.0)),x+3,top+2],fill=foam)
def st1(d): wave(d,0,26,GY-14,SPEC[3],SPEC[0]); smoke(d,[(8,GY-24),(16,GY-30)],(200,205,210))
def st2(d): wave(d,20,100,GY-34,SPEC[2],SPEC[0]); smoke(d,[(40,GY-44),(60,GY-48),(86,GY-46)],(220,224,228))
def st3(d): wave(d,60,140,GY-48,SPEC[2],SPEC[0]); wave(d,60,140,GY-30,SPEC[1],SPEC[0]); smoke(d,[(70,GY-56),(96,GY-60),(120,GY-58),(84,GY-66)],(230,232,236))
def st4(d): smoke(d,[(60,GY-52),(84,GY-60),(110,GY-54),(98,GY-68),(70,GY-66)],(220,224,228)); sq(d,[(52,GY-3),(80,GY-2),(110,GY-3)],SPEC[2],3)
rows.append(('Scalding tempest  mage_scalding_tempest (epic x1.6, Water)',[scene2(fx_front=st1),scene2(fx_front=st2),scene2(fx_front=st3,foe_tint=((207,87,60),0.35)),scene2(fx_front=st4,foe_tint=((207,87,60),0.3))],['a boiling wave rises at the left, steam','it sweeps across the line','the crest breaks over the foes, scalding','the wave drains, steam rises'],'reuses: fx_splash on the crest. New: wave + steam (code); a painted wave = 2 gens, optional'))
# S4 deadeye volley
def dv(d,pts,col=BONE):
    for x,y in pts: d.line([x,y,x+4,y+10],fill=col); d.polygon([(x+3,y+11),(x+5,y+11),(x+4,y+14)],fill=col)
def dv1(d): d.arc([6,GY-70,60,GY-10],200,330,fill=BONE2)
def dv2(d): dv(d,[(46,0),(54,12),(62,6),(70,14),(78,2),(86,10),(94,6),(102,14),(110,4),(118,10)],BONE)
def dv3(d):
    for x in FOES: d.line([x+22,GY-34,x+22,GY-2],fill=BONE2,width=2); d.polygon([(x+19,GY-34),(x+25,GY-34),(x+22,GY-42)],fill=BONE)
    d.line([78,0,78,34],fill=SPEC[0],width=3); d.polygon([(72,34),(84,34),(78,48)],fill=SPEC[0])
def dv4(d):
    d.line([92,GY-52,92,GY-2],fill=BONE,width=4); d.polygon([(86,GY-52),(98,GY-52),(92,GY-62)],fill=BONE2); sq(d,[(84,GY-8),(100,GY-12),(76,GY-4),(108,GY-6)],BONE,2)
rows.append(('Great volley  ranger_deadeye_volley (epic x1.7, Wind)',[scene2(fx_front=dv1),scene2(fx_front=dv2,dark=0.15),scene2(fx_front=dv3,dark=0.1),scene2(fx_front=dv4,foe_tint=(SPEC[0],0.5))],['the bow is raised, the volley arcs off screen','arrows rain in a curve over the line','each foe pinned; a giant arrow falls','the giant arrow lands, flash'],'reuses: fx_arrows. New: giant arrow (code), or a painted giant arrow = 1 gen, optional'))
# S5 void drain
def vd1(d): d.line([60,GY-30,56,GY-34,48,GY-30],fill=VOID[2],width=2)
def vd2(d):
    d.line([62,GY-26,50,GY-34,38,GY-26,26,GY-30,18,GY-26],fill=VOID[1],width=3); sq(d,[(54,GY-30),(40,GY-30),(28,GY-28)],VOID[0],2)
def vd3(d):
    d.line([62,GY-26,50,GY-34,38,GY-26,26,GY-30,18,GY-26],fill=VOID[2],width=2); sq(d,[(46,GY-33),(32,GY-28),(22,GY-30),(14,GY-26)],VOID[0],2)
    d.ellipse([0,GY-50,28,GY-4],outline=VOID[1])
def vd4(d): sq(d,[(20,GY-34),(26,GY-26),(14,GY-30)],VOID[0],2)
rows.append(('Tendril drain  void_drain (common, Void)',[scene2(fx_front=vd1),scene2(fx_front=vd2,foe_tint=(SLATE,0.3)),scene2(fx_front=vd3,foe_tint=(SLATE,0.5)),scene2(fx_front=vd4)],['a dark tendril reaches from the foe','it thickens; its strength flows along it','the hero glows violet, the foe greys','it snaps; the last motes sink in'],'CODE ONLY, 0 gens'))
# S6 berserk
def br2(d): d.rectangle([10,GY-52,34,GY-4],outline=hx(0xA53030))
def br3(d):
    d.polygon([(70,0),(86,0),(80,GY),(76,GY)],fill=hx(0xCF573C),outline=hx(0xDE9E41)); d.line([78,0,78,GY],fill=hx(0xFFF6E0),width=2)
    d.line([60,GY,96,GY],fill=hx(0x5A1A14)); sq(d,[(64,GY-8),(92,GY-6),(72,GY-14)],hx(0xCF573C),2)
def br4(d): d.line([78,10,78,GY],fill=hx(0x602C2C)); sq(d,[(70,GY-4),(86,GY-5)],hx(0x884B2B),2)
rows.append(('Berserk cleave  orc_berserk_rage (rare x1.5, Fire)',[scene2(edge_red=0.5,hero_scale=0.9),scene2(edge_red=0.9,hero_scale=1.25,fx_front=br2),scene2(edge_red=0.7,hero_scale=1.25,hero_dx=34,fx_front=br3,foe_tint=(hx(0xFFF6E0),0.6),shake=2),scene2(edge_red=0.3,fx_front=br4)],['the hero crouches, the screen edge pulses red','he swells, a red aura','one heavy vertical cleave, red afterimage','the afterimage fades, the edge clears'],'CODE ONLY, 0 gens'))
# M1 giant foot + skeletons
def m1c(d): d.line([60,GY,64,GY+3,70,GY,76,GY+3,82,GY,88,GY+3,96,GY],fill=VOID[1])
def m1d(d):
    for x,h in [(66,12),(78,20),(90,14)]: arm(d,x,GY,h)
    for x,y in [(72,GY-16),(86,GY-12)]: skull(d,x,y)
    d.line([56,GY,62,GY+3,70,GY,78,GY+3,86,GY,94,GY+3,102,GY],fill=VOID[1])
def m1e(d):
    d.polygon([(60,GY),(70,GY-14),(86,GY-18),(98,GY-12),(106,GY)],fill=BONE3)
    for x,y in [(66,GY-6),(76,GY-12),(88,GY-14),(98,GY-6)]: skull(d,x,y)
rows.append(('MIX  giant foot + skeletons in its crack  (existing giant_foot + void_blast mound)',[scene2(layers=[L_strip('fx_giant_foot',0,78,GY-80,100)]),scene2(layers=[L_strip('fx_dust',3,60,GY-12,56),L_strip('fx_dust',3,98,GY-12,56)],fx_front=m1c),scene2(fx_front=m1d,dark=0.15),scene2(fx_front=m1e,dark=0.2)],['the giant foot falls','it stamps: dust, the ground cracks','skeletons claw up out of the crack','they heap and drag the foe down'],'reuses: fx_giant_foot, fx_dust. New: skeleton mound (already counted in the 6 gens). +0 gens'))
# M2 swords in the blizzard
def m2snow(d):
    random.seed(4)
    for i in range(30):
        x=random.randint(0,W); y=random.randint(0,GY); d.line([x,y,x-5,y+5],fill=ICE[1] if i%2 else ICE[0])
def icebox(d,k=1):
    for x in FOES: d.rectangle([x+6,GY-40,x+42,GY],outline=ICE[1]); d.line([x+6,GY-40,x+14,GY-32],fill=ICE[0])
def m2a(d): m2snow(d); icebox(d)
def swd(d,x,tip):
    d.polygon([(x-2,tip-30),(x+2,tip-30),(x,tip)],fill=hx(0xFFFBE8)); d.rectangle([x-5,tip-33,x+5,tip-31],fill=hx(0xF4D870))
def m2b(d): m2snow(d); icebox(d); [swd(d,x+22,30+i*6) for i,x in enumerate(FOES)]
def m2c(d):
    m2snow(d)
    for x in FOES:
        swd(d,x+22,GY+2)
        for (dx,dy) in [(-14,-30),(10,-34),(-4,-40),(18,-22),(-18,-18)]: d.polygon([(x+22+dx,GY+dy),(x+22+dx+4,GY+dy+2),(x+22+dx+1,GY+dy+6)],fill=ICE[0])
def m2d(d): [swd(d,x+22,GY+2) for x in FOES]; sq(d,[(60,GY-30),(90,GY-34),(116,GY-30),(74,GY-44)],hx(0xF4D870),2)
rows.append(('MIX  rain of swords in the blizzard  (wrath_of_dawn x winter_hush, both already built)',[scene2(fx_front=m2a,dark=0.3,foe_tint=(ICE[1],0.5)),scene2(fx_front=m2b,dark=0.35,foe_tint=(ICE[1],0.5)),scene2(fx_front=m2c,dark=0.15),scene2(fx_front=m2d)],['the blizzard has frozen the line','swords of light fall into the snow','the swords stab; the ice shatters','shards fall, swords rise as motes'],'reuses: rain + blizzard (built). New: the shatter (code). 0 gens'))
# M3 hand cut then earth crack
def m3a(d): ghand(d,-6,6,SPEC[2],SPEC[1],1.05); d.polygon([(66,2),(70,2),(70,56),(68,62),(66,56)],fill=SPEC[0]); d.rectangle([62,0,74,3],fill=SPEC[1])
def m3b(d): ghand(d,-8,2,SPEC[2],SPEC[1],1.05); d.polygon([(18,34),(138,30),(138,40),(18,38)],fill=SPEC[0])
def m3c(d):
    ghand(d,-8,2,SPEC[3],SPEC[2],1.0)
    d.line([20,GY,50,GY+3,70,GY,90,GY+4,110,GY,138,GY+3],fill=hx(0x2A2418),width=2)
    sq(d,[(54,GY-6),(78,GY-10),(98,GY-6),(118,GY-12)],hx(0x8A7A4A),3); sq(d,[(66,GY-16),(106,GY-18)],hx(0xD8C890),2)
def m3d(d): d.line([20,GY,50,GY+3,70,GY,90,GY+4,110,GY,138,GY+3],fill=hx(0x2A2418),width=2); sq(d,[(54,GY-2),(78,GY-1),(98,GY-3),(118,GY-1)],hx(0x5A4A2A),3)
rows.append(('MIX  giant hand\'s sword cut + earth crack  (warrior_matriarch_reckoning x Earth)',[scene2(fx_front=m3a),scene2(fx_front=m3b,foe_tint=(SPEC[0],1.0)),scene2(fx_front=m3c),scene2(fx_front=m3d)],['the hand raises the giant sword','the one enormous cut across the line','the ground splits along the cut, rocks rise','rubble settles in the crack'],'reuses: giant hand + blade (painted, counted). New: crack + rocks (code). +0 gens'))
# M4 pillars + meteor
def m4a(d): [zz(d,x,ELEC[0],3,i+1) for i,x in enumerate((64,92,120))]
def m4b(d):
    [zz(d,x,ELEC[2],1,i+1) for i,x in enumerate((64,92,120))]
    d.line([64,4,92,4],fill=ELEC[0]); d.line([120,4,92,4],fill=ELEC[0]); d.ellipse([80,0,104,12],outline=ELEC[0],fill=(40,50,90))
def m4d(d): zz(d,92,ELEC[1],1,3); sq(d,[(70,GY-6),(116,GY-8),(84,GY-30),(104,GY-26)],hx(0xF2C14E),2); d.ellipse([70,GY-4,114,GY+3],outline=ELEC[1])
rows.append(('MIX  lightning pillars pull down a meteor  (arcane_convergence x mage_meteor)',[scene2(fx_front=m4a,dark=0.3),scene2(fx_front=m4b,dark=0.35),scene2(layers=[L_strip('fx_meteor',2,92,GY-52,80)],fx_front=lambda d:zz(d,92,ELEC[1],1,3),dark=0.25),scene2(layers=[L_strip('fx_burst',6,92,GY-16,72)],fx_front=m4d)],['three pillars strike','their arcs open a rift overhead','a meteor rides down the great pillar','it lands: burst, crater, lightning crackle'],'reuses: fx_meteor, fx_burst + pillars (built). 0 gens'))
S=2;PAD=12
font=ImageFont.load_default(size=15);small=ImageFont.load_default(size=12)
cw,ch=W*S,H*S
def sheet(rs,name,head):
    out=Image.new('RGB',(4*cw+5*PAD,len(rs)*(ch+60)+50),(9,10,20)); d=ImageDraw.Draw(out)
    d.text((PAD,6),head,fill=(199,207,204),font=font); y=30
    for title,fr,caps,art in rs:
        d.text((PAD,y),title,fill=(242,193,78),font=font); d.text((PAD,y+18),art,fill=(115,190,211),font=small); y+=36
        for i,im in enumerate(fr):
            x=PAD+i*(cw+PAD); out.paste(im.resize((cw,ch),Image.NEAREST).convert('RGB'),(x,y)); d.text((x,y+ch+2),caps[i],fill=(168,181,178),font=small)
        y+=ch+30
    out.save(name)
sheet(rows[0:3],'/tmp/sb/show2_a.png','More showpieces (1/3), in code, reusing the existing strips')
sheet(rows[3:6],'/tmp/sb/show2_b.png','More showpieces (2/3)')
sheet(rows[6:10],'/tmp/sb/show2_c.png','Mixes with what we already have (3/3)')
print('ok')
