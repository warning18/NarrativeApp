from PIL import Image, ImageDraw, ImageFont
import math, random
R='/home/user/NarrativeApp/assets/visuals/'
def hx(v): return ((v>>16)&255,(v>>8)&255,v&255)
BG=(16,20,31);GND=(32,46,55);SLATE=(57,74,80);INK=(9,10,20)
hero=Image.open(R+'heroes/anim/human_cleric_idle_east.png').crop((0,0,48,48)).convert('RGBA')
MANA=[hx(c) for c in (0xA4DDDB,0x73BED3,0x4F8FBA,0x253A5E)]
HEAL=[hx(c) for c in (0xFFF6E0,0xD0DA91,0xA8CA58,0x75A743)]
SHLD=[hx(c) for c in (0xEBEDE9,0xA4DDDB,0x73BED3,0x3C5E8B)]
STONE=[hx(c) for c in (0xA8B5B2,0x819796,0x577277,0x394A50)]
LIGHT=[hx(c) for c in (0xFFFBE8,0xF4D870,0xC8A030,0x5A4A1A)]
WARM=[hx(c) for c in (0xFFE9A0,0xF08A2A,0xC4421C,0x5A1A14)]
W,H=96,84;GY=70;CX=48
def base(bg_dark=0):
    im=Image.new('RGBA',(W,H),BG+(255,)); d=ImageDraw.Draw(im)
    d.rectangle([0,GY-2,W,H],fill=GND); d.line([0,GY-2,W,GY-2],fill=SLATE)
    return im
def hero_on(im,dx=0,dy=0,scale=1.0):
    h=hero if scale==1 else hero.resize((int(48*scale),int(48*scale)),Image.NEAREST)
    im.alpha_composite(h,(CX-h.width//2+dx,GY-h.height+2+dy))
def layer(im,fn):
    ov=Image.new('RGBA',(W,H),(0,0,0,0)); fn(ImageDraw.Draw(ov)); im.alpha_composite(ov)
def rgba(c,a): return (c[0],c[1],c[2],int(a*255))
def ell(d,cx,cy,rx,ry,col,a,fill=False,w=1):
    box=[cx-rx,cy-ry,cx+rx,cy+ry]
    if fill: d.ellipse(box,fill=rgba(col,a))
    else: d.ellipse(box,outline=rgba(col,a),width=w)
def sq(d,pts,col,a=1,s=2):
    for x,y in pts: d.rectangle([x,y,x+s-1,y+s-1],fill=rgba(col,a))
def frame(fx_back=None,fx_front=None,dx=0,dy=0,scale=1.0):
    im=base()
    if fx_back: layer(im,fx_back)
    hero_on(im,dx,dy,scale)
    if fx_front: layer(im,fx_front)
    return im
rows=[]
# ---- MANA: ring on the ground, columns of light rising, settles into an aura
def mana(k):
    def back(d):
        r=[10,20,26,0][k]
        if r: ell(d,CX,GY,r,r*0.28,MANA[1],0.9,w=2); ell(d,CX,GY,r-4,(r-4)*0.28,MANA[0],0.6)
        if k in (1,2):
            for i,x in enumerate((-18,-10,-3,5,12,19)):
                h=[16,26,36,22,30,18][i]*(0.6 if k==1 else 1)
                d.rectangle([CX+x,GY-h,CX+x+2,GY],fill=rgba(MANA[1],0.55)); d.rectangle([CX+x,GY-h,CX+x,GY],fill=rgba(MANA[0],0.8))
        if k==3: ell(d,CX,GY-20,24,34,MANA[1],0.28,fill=True); ell(d,CX,GY-20,16,26,MANA[0],0.18,fill=True)
    def front(d):
        random.seed(k+3)
        n=[3,8,10,6][k]
        for i in range(n):
            x=CX+random.randint(-22,22); y=GY-random.randint(4,60 if k else 14); sq(d,[(x,y)],MANA[0] if i%2 else MANA[1],0.9)
    return frame(back,front)
rows.append(('MANA  basic_focus, cleric_prayer, mage_channel: a blue glow from the ground',[mana(i) for i in range(4)],['a ring lights on the floor','columns of light rise round the hero','motes stream up','settles into a soft aura'],'CODE (element ramps: Water/mana blues)'))
# ---- HEAL: shower of light from above
def heal(k):
    def back(d):
        if k>=2: ell(d,CX,GY-18,24,34,HEAL[2],0.18+0.08*(k==2),fill=True)
    def front(d):
        random.seed(5+k)
        n=[5,16,20,0][k]
        for i in range(n):
            x=CX+random.randint(-24,24); y=random.randint(0,GY-16)
            d.line([x,y,x-2,y+8],fill=rgba(HEAL[1] if i%2 else HEAL[0],0.9)); d.rectangle([x-2,y+8,x-2,y+8],fill=rgba(HEAL[0],1))
        if k>=2:
            sq(d,[(CX-16,GY-34),(CX+14,GY-40),(CX-6,GY-50),(CX+18,GY-24),(CX-20,GY-18)],HEAL[0],0.9)
        if k==3: sq(d,[(CX-12,GY-30),(CX+10,GY-36),(CX+16,GY-18)],HEAL[1],0.8)
    return frame(back,front)
rows.append(('HEAL  basic_mend, bind_wounds, quick_heal, mending_touch: a shower of light from above',[heal(i) for i in range(4)],['the first drops of light fall','a shower, green-gold streaks','sparkles where they land, a soft glow, +HP','the sparkles settle'],'CODE (Light/green-gold; sparkle drops)'))
# ---- SHIELD small and big
def shield_shape(d,cx,cy,w,h,col,edge,a):
    pts=[(cx-w,cy-h//2),(cx+w,cy-h//2),(cx+w,cy+h//6),(cx,cy+h//2),(cx-w,cy+h//6)]
    d.polygon(pts,fill=rgba(col,a*0.55),outline=rgba(edge,a))
    d.line([cx,cy-h//2,cx,cy+h//2],fill=rgba(edge,a*0.6))
def shield(big,k):
    def front(d):
        s=[0.4,0.8,1.0,0.95][k]; a=[0.5,0.9,1.0,0.5][k]
        if big:
            ell(d,CX,GY-22,int(34*s),int(44*s),SHLD[1],a*0.3,fill=True); ell(d,CX,GY-22,int(34*s),int(44*s),SHLD[0],a,w=2)
            shield_shape(d,CX+22,GY-22,int(16*s),int(40*s),SHLD[2],SHLD[0],a)
            if k==2:
                for (x,y) in [(CX-20,GY-40),(CX+24,GY-44),(CX-26,GY-14)]: sq(d,[(x,y)],SHLD[0],1)
        else:
            shield_shape(d,CX+16,GY-20,int(8*s),int(22*s),SHLD[2],SHLD[0],a)
            if k==2: sq(d,[(CX+12,GY-30),(CX+24,GY-26)],SHLD[0],1)
    return frame(None,front)
rows.append(('SHIELD, small  basic_guard / brace (block 3): a small shield on the hero',[shield(False,i) for i in range(4)],['a small shield forms in front','it hardens','a flash on the rim','it settles, faint'],'CODE. Size from the block amount on the number (display only)'))
rows.append(('SHIELD, big  celestial_ward / mage_glacial_ward (block 12): a dome and a big shield',[shield(True,i) for i in range(4)],['a dome and a big shield form','they harden','flash and glints on the rim','they settle round the hero'],'CODE. Same code, bigger, picked by the block amount; no Core field needed'))
# ---- STONE SHIELD
def stone(k):
    def back(d):
        if k==0:
            d.line([CX-26,GY,CX-18,GY+3,CX-8,GY,CX+4,GY+3,CX+14,GY,CX+26,GY+3],fill=rgba(STONE[3],1)); sq(d,[(CX-24,GY-4),(CX+20,GY-5)],STONE[1],0.8)
    def front(d):
        specs=[(-24,0),(-14,0),(14,0),(24,0)]
        hs=[0,[10,16,16,10],[22,30,30,22],[26,34,34,26]][k] if k else [0,0,0,0]
        for i,(x,_) in enumerate(specs):
            h=hs[i]
            if h: d.rectangle([CX+x-4,GY-h,CX+x+4,GY],fill=rgba(STONE[2],1),outline=rgba(STONE[3],1)); d.rectangle([CX+x-3,GY-h+1,CX+x-1,GY-h+3],fill=rgba(STONE[0],1))
        if k==3:
            d.rectangle([CX-18,GY-40,CX+18,GY-36],fill=rgba(STONE[2],1),outline=rgba(STONE[3],1)); d.rectangle([CX-14,GY-38,CX+14,GY-37],fill=rgba(STONE[1],1))
            ell(d,CX,GY-20,26,34,STONE[0],0.35,w=2)
    return frame(back,front)
rows.append(('STONE SHIELD  bulwark_stance, iron_stance, stone_resolve, thornwall: plates rise from the ground and lock',[stone(i) for i in range(4)],['the ground cracks in a ring','slabs rise round the hero','they grow and lean in','they lock: a stone shell, glowing edge'],'CODE. A painted slab set (rise + lock) would be 3 gens, optional'))
# ---- RADIANCE: light shaft from above
def radiance(k):
    def back(d):
        top=[0,8,16,10][k]; a=[0,0.28,0.4,0.22][k]
        if k:
            d.polygon([(CX-8,0),(CX+8,0),(CX+24,GY),(CX-24,GY)],fill=rgba(LIGHT[1],a)); d.polygon([(CX-4,0),(CX+4,0),(CX+12,GY),(CX-12,GY)],fill=rgba(LIGHT[0],a*0.8))
            ell(d,CX,GY,[0,16,26,20][k],[0,5,7,5][k],LIGHT[1],0.8,w=2)
    def front(d):
        random.seed(11+k)
        for i in range(0 if k==0 else 9):
            x=CX+random.randint(-14,14); y=random.randint(8,GY-6); sq(d,[(x,y)],LIGHT[0],0.9,1)
    return frame(back,front)
rows.append(('RADIANCE  cleric_sanctuary, lantern_ward, hallowed_sanctuary: a shaft of light from above',[radiance(i) for i in range(4)],['','a shaft of light opens over the hero','it widens: dust motes, a halo on the floor','it narrows to a soft glow'],'CODE (Light ramp)'))
# ---- SHOUT
def shout(k):
    def back(d):
        for i,r in enumerate([[10],[16,28],[24,38,52],[34,48]][k]):
            ell(d,CX,GY,r,r*0.26,WARM[1],max(0.2,0.9-0.2*i),w=2)
    def front(d):
        random.seed(2+k)
        for i in range([2,6,8,3][k]):
            x=CX+random.randint(-30,30); y=GY-random.randint(6,[10,30,44,26][k]); sq(d,[(x,y)],WARM[0] if i%2 else WARM[1],0.9)
    return frame(back,front,scale=1.0 if k in(0,3) else 1.12)
rows.append(('SHOUT  rallying_shout, warcry, war_shout: rings on the ground, embers rising',[shout(i) for i in range(4)],['he draws breath, a ring','rings spread from his feet','embers fly up, he swells','the rings fade'],'CODE (Fire ramp for war shouts, Light for rally)'))
S=3;PAD=12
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
sheet(rows[:2],'/tmp/sb/aura_a.png','Self buffs as auras (storyboard in code): mana and heal')
sheet(rows[2:4],'/tmp/sb/aura_b.png','Shield: small against big')
sheet(rows[4:],'/tmp/sb/aura_c.png','Stone shield, radiance and shout')
print('ok')
