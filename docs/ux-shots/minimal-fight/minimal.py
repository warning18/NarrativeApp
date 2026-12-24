import sys, glob, math, os
sys.path.insert(0,'/tmp/colw')
from col import K, font, text, line as _line, blow_icon, burst, PAPER, GOLD, RED, RED_D
from PIL import Image, ImageDraw, ImageFilter
A='/tmp/art_min/'; SP='/tmp/sprites/'
DOT_B=(70,140,235); DOT_O=(238,140,40)
def load(p): return Image.open(p).convert('RGBA')
def up(im,s): return im.resize((im.width*s,im.height*s),Image.NEAREST)
def bbox(im): return im.getbbox()
def scene(kind,H):
    if kind=='tower': p=load(A+'band1.png').convert('RGB'); p=up(p,2) if p.width<720 else p   # 360x640 dp -> x2 canvas
    else: p=up(load(A+'descent_hall.png').convert('RGB'),4)
    if p.size!=(720,1280): p=p.resize((720,1280),Image.NEAREST)
    W=720; Hc=H*K; top=(H-640)*K if H>640 else 0
    topc=p.getpixel((10,2)); botc=p.getpixel((10,1270))
    im=Image.new('RGB',(W,Hc),topc)
    off_top=40*K if H>640 else 0
    im.paste(p,(0,off_top))
    # bottom: fade the floor to a dark strip for the dice
    d=Image.new('RGBA',(W,Hc),(0,0,0,0)); dd=ImageDraw.Draw(d)
    y0=(540+ (off_top//K))*K; 
    for y in range(y0,Hc):
        a=min(235,int(235*(y-y0)/max(1,(Hc-y0)*.55)))
        dd.line([(0,y),(W,y)],fill=(10,8,16,a))
    im.paste(d,(0,0),d)
    # the rest of the ceiling above the plate: fade
    return im.convert('RGBA'), off_top//K
def sprite_at(im,img,cx,feet_y,s,ground_pad=0,alpha=255,tint=None):
    sp=up(img,s)
    if tint:
        sp=Image.composite(Image.new('RGBA',sp.size,tint+(255,)),sp,sp.getchannel('A').point(lambda v:90 if v>0 else 0))
    bb=img.getbbox()
    bottom=bb[3]
    x=int(cx*K-sp.width/2); y=int(feet_y*K-bottom*s*K/ K*1) 
    # image scale: native px -> dp is s; canvas px = s*K
    sp=sp.resize((img.width*s*K//1,img.height*s*K//1),Image.NEAREST) if False else up(img,s*K)
    if tint:
        mask=sp.getchannel('A')
        col=Image.new('RGBA',sp.size,tint+(0,)); 
        sp=Image.blend(sp,Image.composite(Image.new('RGBA',sp.size,tint+(255,)),sp,mask),.35)
    x=int(cx*K-sp.width/2); y=int(feet_y*K-bottom*s*K)
    if alpha<255:
        a=sp.getchannel('A').point(lambda v:v*alpha//255); sp.putalpha(a)
    im.alpha_composite(sp,(x,y))
    top=(feet_y*K-(bottom-bb[1])*s*K)/K
    return top, (bb[2]-bb[0])*s/2
def hp(d,x,y,w,frac,pre=0,col=RED,dim=False):
    d.rectangle([(x-1)*K,(y-1)*K,(x+w+1)*K,(y+4)*K],fill=(8,8,12))
    d.rectangle([x*K,y*K,(x+w)*K,(y+3)*K],fill=RED_D)
    d.rectangle([x*K,y*K,(x+w*frac)*K,(y+3)*K],fill=col)
    if pre: d.rectangle([(x+w*max(0,frac-pre))*K,y*K,(x+w*frac)*K,(y+3)*K],fill=(231,144,144))
def dots(d,x,y,b,o,more=0):
    cx=x
    for n,c in ((b,DOT_B),(o,DOT_O)):
        for i in range(n):
            d.ellipse([(cx-3)*K,(y-3)*K,(cx+3)*K,(y+3)*K],fill=c,outline=(8,8,12),width=2); cx+=8
    if more: text(d,(cx+1,y),f'+{more}',11,anchor='lm')
def die_img(name,scale=1): 
    im=load(SP+name+'.png'); bb=im.getbbox(); im=im.crop(bb); return im,bb
def paste_die(im,name,cx,cy):
    sp=load(SP+name+'.png'); full=sp.size[0]
    # sprites are 240x240 dp captured at 2x: the die is centred
    im.alpha_composite(sp,(int(cx*K-full/2),int(cy*K-full/2)))
def btn(d,cx,cy,g,sub=None,r=22,on=True):
    c=PAPER if on else (130,126,112)
    d.ellipse([(cx-r)*K,(cy-r)*K,(cx+r)*K,(cy+r)*K],fill=(14,14,20),outline=c,width=3)
    if g=='reroll':
        d.arc([(cx-9)*K,(cy-9)*K,(cx+9)*K,(cy+9)*K],40,330,fill=c,width=4)
        d.polygon([((cx+6)*K,(cy-12)*K),((cx+14)*K,(cy-4)*K),((cx+4)*K,(cy-3)*K)],fill=c)
    elif g=='keep': d.line([((cx-9)*K,cy*K),((cx-2)*K,(cy+8)*K),((cx+10)*K,(cy-8)*K)],fill=c,width=5)
    elif g=='spell':
        for a in range(0,360,72): d.line([(cx*K,cy*K),((cx+9*math.cos(math.radians(a)))*K,(cy+9*math.sin(math.radians(a)))*K)],fill=(150,200,255),width=4)
    if sub: text(d,(cx,cy+r+8),sub,12,fill=c,anchor='mm')
def brackets(d,cx,top,bottom,hw):
    L=10
    for sx in (-1,1):
        for (y,sy) in ((top,1),(bottom,-1)):
            x=cx+sx*hw
            d.line([(x*K,y*K),((x-sx*L)*K,y*K)],fill=GOLD,width=4); d.line([(x*K,y*K),(x*K,(y+sy*L)*K)],fill=GOLD,width=4)
def build(kind,H,nfoes=1,ally=False,dice=1,aim=None,afflict=False,gauge=False,elite=False,weather=False,state='rolled',popover=None,foe_shift=0,hero_flash=False,spells=False):
    im,off=scene(kind,H); d=ImageDraw.Draw(im)
    feet=(575 if H>640 else 520)+ (off if H>640 else 0) if False else (off+545 if H>640 else 505)
    foefiles=sorted(glob.glob(A+('tower/*_south.png' if kind=='tower' else 'descent/*_south.png')))
    pool=[f for f in foefiles if 'angel' not in f]
    pick=pool[:3] if kind=='tower' else [f for f in pool if 'caiman' in f or 'jaguar' in f or 'liana' in f][:3] or pool[:3]
    names=['street_bandit_south.png','harbor_rat_south.png','inquisition_soldier_south.png'] if kind=='tower' else ['descent_jaguar_south.png','descent_thorn_liana_south.png','descent_caiman_south.png']
    pick=[A+('tower/' if kind=='tower' else 'descent/')+n for n in names]
    xs={1:[262],2:[185,282],3:[140,232,322]}[nfoes]; sc=3 if nfoes<=2 else 2
    # hero (small, left)
    hero=load('/tmp/col/hero_back_realistic.png'); hx=58 if nfoes<3 else 40
    htop,_=sprite_at(im,hero,hx,feet,2)
    if ally:
        a=load('/tmp/col/hero_back_realistic.png'); sprite_at(im,a,hx+40,feet,2,tint=(90,200,120))
    foe_info=[]
    for i,(x,f) in enumerate(zip(xs,pick[:nfoes])):
        img=load(f); alpha=255
        if aim is not None and aim!=i: alpha=170
        fy=feet-(2 if foe_shift and i==(aim or 0) else 0)
        top,hw=sprite_at(im,img,x+(foe_shift if i==(aim or 0) else 0),fy,sc,alpha=alpha)
        foe_info.append((x,top,hw,img))
    d=ImageDraw.Draw(im)
    # foes: line above the head, dots under its left end, the next blow at its right end
    for i,(x,top,hw,img) in enumerate(foe_info):
        w=int(min(74,hw*2+10)) if nfoes>1 else 86
        lx=min(x-w/2-8, 354-w-34); ly=top-24
        aimed=(aim==i)
        hpf=.62 if (aim==i and state=='hit') else (1.0 if i!=0 else .84)
        col=(235,176,60) if (elite and i==0) else RED
        hp(d,lx,ly,w,hpf,pre=(12/60 if aimed and state!='hit' else 0),col=col)
        if elite and i==0: d.polygon([((lx-10)*K,(ly+4)*K),((lx-6)*K,(ly-4)*K),((lx-2)*K,(ly+1)*K),((lx+2)*K,(ly-4)*K),((lx+6)*K,(ly+4)*K)],fill=GOLD,outline=(8,8,12))
        blow_icon(d,lx+w+5,ly-4,[12,7,9][i],hot=False)
        if afflict and i==0: dots(d,lx+3,ly+10,2,4,more=3)
        else: dots(d,lx+3,ly+10,(i==0)+(i==2),(i==1)+(1 if i==0 and nfoes>1 else 0))
        if aimed and state!='hit': brackets(d,x,top-4,feet+4,hw+6)
    # hero line + dots (+ gauge), a little above the head and to the right
    hy=htop-12; hxx=hx-6
    hp(d,hxx,hy,70,1.0 if not hero_flash else .78)
    text(d,(hxx-6,hy+1),'29' if not hero_flash else '23',12,anchor='rm')
    dots(d,hxx+3,hy+10,1,0 if not hero_flash else 1)
    if gauge:
        for k in range(5): d.rectangle([(hxx+k*13)*K,(hy+17)*K,(hxx+k*13+10)*K,(hy+21)*K],fill=GOLD if k<3 else (60,52,34),outline=(8,8,12),width=1)
    if ally:
        hp(d,hx+40-6,hy+ (htop-htop),52,.8,col=(80,200,120)) if False else None
        hp(d,hx+34,hy-8,44,.8,col=(80,200,120)); 
    if hero_flash: text(d,(hx,hy-14),'-6',24,fill=(255,120,110),anchor='mm')
    # dice zone
    dy=706 if H>640 else 592
    if dice==1:
        name='die76_held' if state=='kept' else ('die76_5' if state in ('rolled','kept') else 'die76_dim')
        paste_die(im,name,180,dy)
        if state=='rolled': btn(d,80,dy,'reroll','2'); btn(d,280,dy,'keep')
        if state=='kept': btn(d,80,dy,'reroll','2',on=False); btn(d,280,dy,'keep',on=False)
        if state in ('rolled','kept'): text(d,(180,dy+50),'Strike 12',14,anchor='mm')
        if state=='kept': text(d,(180,dy-60),'Swipe up',14,fill=GOLD,anchor='mm')
    else:
        paste_die(im,'die52_held',142,dy); paste_die(im,'die52_3',218,dy); btn(d,58,dy,'reroll','1'); 
        text(d,(180,dy+46),'tap a die to keep it · swipe up throws the kept',11,anchor='mm')
    if spells:
        btn(d,28,dy-70,'spell',r=18)
        # the opened list
        d.rounded_rectangle([8*K,(dy-170)*K,128*K,(dy-96)*K],radius=10,fill=(12,12,18),outline=PAPER,width=2)
        for j,(nm,mp) in enumerate((('Fire bolt','3'),('Mend','2'),('Ward','2'))):
            text(d,(16,dy-162+j*22+9),nm,12,anchor='lm'); text(d,(120,dy-162+j*22+9),mp,12,fill=(150,200,255),anchor='rm')
    if popover=='afflictions' and foe_info:
        x,top,hw,_=foe_info[0]
        px,py=max(6,x-80),top-122
        d.rounded_rectangle([px*K,py*K,(px+150)*K,(py+88)*K],radius=10,fill=(12,12,18),outline=PAPER,width=2)
        for j,(nm,n,c) in enumerate((('Guard 2',1,DOT_B),('Shield 6',1,DOT_B),('Burn 3 turns',1,DOT_O),('Chill 2',1,DOT_O))):
            d.ellipse([(px+8-3)*K,(py+10+j*19-3)*K,(px+8+3)*K,(py+10+j*19+3)*K],fill=c); text(d,(px+18,py+10+j*19),nm,12,anchor='lm')
        text(d,(px+142,py+82),'+3 more',10,anchor='rm',bold=False)
    if weather:
        text(d,(14,22),'Rain · Fire -30%',12,anchor='lm')
        g=Image.new('RGBA',im.size,(0,0,0,0)); gd=ImageDraw.Draw(g)
        for k in range(60):
            xx=(k*97)%360; yy=(k*53)%700
            gd.line([(xx*K,yy*K),((xx-6)*K,(yy+22)*K)],fill=(190,210,230,70),width=2)
        im.alpha_composite(g)
    text(ImageDraw.Draw(im),(14,6),'9:41',11,fill=(200,200,205),bold=False)
    return im.convert('RGB')
