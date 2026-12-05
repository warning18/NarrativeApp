import random
from PIL import Image, ImageDraw, ImageFilter

INK=(11,13,20,255); SLATE=(57,74,80,255); CREAM=(231,225,205,255); SHADE=(201,194,166,255)
RED=(142,20,26,255); REDD=(93,12,16,255); GOLD=(201,162,75,255); MOSS=(46,111,104,255); MOSSD=(28,70,66,255); FIRE=(224,140,40,255); FIRE2=(240,200,80,255)

def canvas(w,h): return Image.new('RGBA',(w,h),(0,0,0,0))

def rect(d,x0,y0,x1,y1,c): d.rectangle([x0,y0,x1-1,y1-1],fill=c)

def column(d,x,y0,y1,w=10,broken=0):
    top=y0+broken
    rect(d,x,top,x+w,y1,CREAM); rect(d,x,top,x+2,y1,SHADE)
    for k in range(x+3,x+w-1,3): rect(d,k,top+2,k+1,y1-2,SHADE)
    rect(d,x-2,y1-3,x+w+2,y1,SHADE); rect(d,x-2,top,x+w+2,top+2,SHADE) if not broken else None
    if broken:  # jagged top
        for i in range(0,w,2): rect(d,x+i,top-(i%4)-1,x+i+2,top,CREAM)

def curtain(d,x0,x1,y0,y1,left=True):
    rect(d,x0,y0,x1,y1,RED)
    n=0
    for x in range(x0+1,x1,3):
        rect(d,x,y0,x+1,y1,REDD if n%2==0 else RED); n+=1
    # a tied edge
    rect(d,x1-2 if left else x0,y0,x1 if left else x0+2,y1,GOLD)

def valance(d,x0,x1,y0,h):
    rect(d,x0,y0,x1,y0+h,RED)
    for x in range(x0,x1,6):
        rect(d,x,y0,x+1,y0+h,REDD)
    # scalloped lower edge
    for x in range(x0,x1,8):
        d.pieslice([x,y0+h-4,x+8,y0+h+4],0,180,fill=RED)
    rect(d,x0,y0+h-1,x1,y0+h,GOLD)
    for x in range(x0+2,x1,6): rect(d,x,y0+h+1,x+1,y0+h+3,GOLD)

def plant(d,x,y,h=9,flip=1,c=MOSS):
    for i,dx in enumerate((-4,-2,0,2,4)):
        hh=h-abs(dx)
        d.polygon([(x+dx*flip,y),(x+dx*flip+1,y),(x+dx*flip+(dx//2)*flip,y-hh)],fill=c if i%2==0 else MOSSD)

def rubble(d,x,y,w=14):
    random.seed(x*7+y)
    cx=x
    while cx<x+w:
        bw=random.choice([3,4,5]);bh=random.choice([2,3,4])
        rect(d,cx,y-bh,cx+bw,y,SHADE if random.random()<.5 else SLATE); cx+=bw
def brazier(d,x,y):
    rect(d,x+1,y-3,x+9,y-1,SLATE); rect(d,x+4,y-1,x+6,y+6,SLATE); rect(d,x+2,y+6,x+8,y+7,SLATE)
    d.polygon([(x+2,y-3),(x+8,y-3),(x+5,y-12)],fill=FIRE); d.polygon([(x+4,y-3),(x+6,y-3),(x+5,y-8)],fill=FIRE2)
def chain(d,x,y0,y1):
    for y in range(y0,y1,3): rect(d,x,y,x+2,y+2,SLATE if (y//3)%2==0 else INK)

def shadowed(fl,off=(2,3)):
    """fl: RGBA flats; returns flats over their own soft drop shadow."""
    a=fl.split()[3]
    sh=Image.new('RGBA',fl.size,(0,0,0,0))
    blk=Image.new('RGBA',fl.size,(0,0,0,150)); sh.paste(blk,off,a)
    sh=sh.filter(ImageFilter.GaussianBlur(1.2))
    out=Image.new('RGBA',fl.size,(0,0,0,0)); out.alpha_composite(sh); out.alpha_composite(fl); return out

def make(variant,w,h):
    """flats on a grid of 4 logical px; returns (W/4,H/4) RGBA."""
    gw,gh=w//4,h//4
    fl=canvas(gw,gh); d=ImageDraw.Draw(fl)
    g=lambda v: v//4
    if variant>=1:
        # wings: a broken column at each edge of the stage, rubble at its foot
        column(d,0,g(250),g(412),w=6,broken=14)
        column(d,gw-7,g(235),g(412),w=6,broken=8)
        rubble(d,2,g(412),12); rubble(d,gw-16,g(412),12)
        plant(d,gw-4,g(414),6,-1); plant(d,6,g(416),5,1)
    if variant>=2:
        # midground and foreground: a brazier on the stone below the left panel,
        # plants cropping the panels' feet, chains hanging at the corners
        brazier(d,3,g(468))
        for x in range(10,gw-10,13): plant(d,x+random.Random(x).randint(-2,2),g(413),3,1 if x%2 else -1)
        for x in range(8,gw-8,19): plant(d,x,g(250),3,1,MOSSD)
        chain(d,10,g(112),g(160)); chain(d,gw-12,g(112),g(160)); chain(d,gw-18,g(112),g(150))
    if variant>=3:
        # proscenium: a valance across the head of the stage, drapes tied back
        valance(d,0,gw,g(106),2)
        curtain(d,0,5,g(128),g(440),True); curtain(d,gw-5,gw,g(128),g(400),False)
        rect(d,0,g(440),6,g(440)+2,GOLD); rect(d,gw-6,g(400),gw,g(400)+2,GOLD)
    return shadowed(fl)

def compose(base_path,variant,out_path,w):
    base=Image.open(base_path).convert('RGBA')
    bw,bh=base.size  # px at 2x
    lw,lh=bw//2,bh//2
    fl=make(variant,lw,lh)
    fl=fl.resize((bw,bh),Image.NEAREST)
    base.alpha_composite(fl); base.convert('RGB').save(out_path)

if __name__=='__main__':
    for w in (412,360):
        for v in (1,2,3):
            compose(f'/tmp/th/fight-{w}.png',v,f'/tmp/th/v{v}-{w}.png',w)
