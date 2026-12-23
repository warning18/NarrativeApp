import math, os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
K=2                      # canvas px per dp
PX=4                     # canvas px per native pixel (plate x2 dp)
F='/home/user/NarrativeApp/assets/fonts/'
def font(sz,bold=True): return ImageFont.truetype(F+('PixelifySans-SemiBold.ttf' if bold else 'PixelifySans-Regular.ttf'),int(sz*K))
COL='/tmp/col/'
PLATES={'tower':COL+'tower_d_crumbling_statue.png','descent':COL+'colossus_descent.png'}
HERO=COL+'hero_back_realistic.png'
RED=(205,40,40); RED_D=(70,12,14); PAPER=(236,228,208); GOLD=(236,196,92); INK=(14,14,18)
SKY=60                       # dp of sky above the plate on an 800 dp screen; the rest is dark ground below
def top(H): return SKY if H>640 else 0
def plate(name,H):
    p=Image.open(PLATES[name]).convert('RGB')
    p=p.resize((p.width*PX,p.height*PX),Image.NEAREST)          # 720 x 1280
    W=360*K; Hc=H*K; t=top(H)*K
    im=Image.new('RGB',(W,Hc),p.getpixel((5,p.height-3)))
    if t:                                                      # sky: the plate's top rows, flat, fading in
        rowc=p.crop((0,0,p.width,1)).resize((p.width,t))
        im.paste(rowc,(0,0))
    im.paste(p,(0,t))
    below=Hc-(t+p.height)
    if below>0:
        row=p.crop((0,p.height-6,p.width,p.height-5)).resize((p.width,below))
        im.paste(row,(0,t+p.height))
    return im
def text(d,xy,s,sz,fill=PAPER,anchor='la',bold=True):
    f=font(sz,bold); x,y=xy[0]*K,xy[1]*K
    for dx in (-2,0,2):
        for dy in (-2,0,2):
            if dx or dy: d.text((x+dx,y+dy),s,font=f,fill=(10,10,14),anchor=anchor)
    d.text((x,y),s,font=f,fill=fill,anchor=anchor)
def line(d,x,y,w,frac,h=3,col=RED):
    d.rectangle([ (x-1)*K,(y-1)*K,(x+w+1)*K,(y+h+1)*K ],fill=(8,8,12))
    d.rectangle([ x*K,y*K,(x+w)*K,(y+h)*K ],fill=RED_D)
    d.rectangle([ x*K,y*K,(x+w*frac)*K,(y+h)*K ],fill=col)
def blow_icon(d,x,y,n,col=PAPER,hot=False):
    # a tiny claw/strike mark: three diagonal strokes
    c=(255,120,90) if hot else col
    for i in range(3):
        d.line([((x+i*3)*K,(y)*K),((x+i*3+6)*K,(y+10)*K)],fill=(8,8,12),width=int(3.4*K))
        d.line([((x+i*3)*K,(y)*K),((x+i*3+6)*K,(y+10)*K)],fill=c,width=int(1.8*K))
    text(d,(x+16,y-1),str(n),11,fill=c)
def hero(im,cx,feet,scale=2):
    h=Image.open(HERO).convert('RGBA'); h=h.resize((h.width*scale*2,h.height*scale*2),Image.NEAREST)   # dp = native*scale ; canvas = *K
    im.paste(h,(int(cx*K-h.width/2),int(feet*K-h.height)),h); return h.width/K,h.height/K
def die(im,d,cx,cy,face=None,glow=False,size=56,ring=False,dim=False):
    s=size*K; x0,y0=int(cx*K-s/2),int(cy*K-s/2)
    if glow:
        g=Image.new('RGBA',im.size,(0,0,0,0)); gd=ImageDraw.Draw(g)
        gd.rounded_rectangle([x0-14,y0-14,x0+s+14,y0+s+14],radius=26,fill=(236,196,92,120)); g=g.filter(ImageFilter.GaussianBlur(14))
        im.paste(g,(0,0),g)
    d.rounded_rectangle([x0,y0,x0+s,y0+s],radius=14,fill=(222,208,160) if not dim else (150,142,110),outline=(8,8,12),width=3)
    d.rounded_rectangle([x0+8,y0+8,x0+s-8,y0+s-8],radius=8,fill=(92,122,128) if not dim else (70,86,90))
    if face is None:
        text(d,(cx,cy-1),'?',24,fill=GOLD,anchor='mm')
    else:
        # bolt + number
        bx,by=cx,cy-6
        d.polygon([((bx+2)*K,(by-12)*K),((bx-7)*K,(by+2)*K),((bx-1)*K,(by+2)*K),((bx-4)*K,(by+12)*K),((bx+7)*K,(by-3)*K),((bx+1)*K,(by-3)*K)],fill=PAPER,outline=(8,8,12))
        text(d,(cx,cy+13),str(face),13,fill=PAPER,anchor='mm')
    if ring: d.ellipse([x0-10,y0-10,x0+s+10,y0+s+10],outline=GOLD,width=4)
def btn(d,cx,cy,glyph,sub=None,r=22,on=True):
    c=(236,228,208) if on else (120,116,104)
    d.ellipse([ (cx-r)*K,(cy-r)*K,(cx+r)*K,(cy+r)*K ],fill=(14,14,20),outline=c,width=3)
    if glyph=='reroll':
        d.arc([ (cx-9)*K,(cy-9)*K,(cx+9)*K,(cy+9)*K ],40,330,fill=c,width=4)
        d.polygon([((cx+6)*K,(cy-12)*K),((cx+14)*K,(cy-4)*K),((cx+4)*K,(cy-3)*K)],fill=c)
    elif glyph=='keep':
        d.line([((cx-9)*K,cy*K),((cx-2)*K,(cy+8)*K),((cx+10)*K,(cy-8)*K)],fill=c,width=5)
    if sub: text(d,(cx,cy+r+9),sub,10,fill=c,anchor='mm')
def statusbar(d):
    text(d,(14,6),'9:41',10,fill=(200,200,205),bold=False)
    d.rectangle([ (320)*K,8*K,(344)*K,14*K ],outline=(200,200,205),width=2)
def burst(im,cx,cy,r=60,col=(255,250,220)):
    g=Image.new('RGBA',im.size,(0,0,0,0)); gd=ImageDraw.Draw(g)
    for a in range(0,360,30):
        x2=cx*K+math.cos(math.radians(a))*r*K; y2=cy*K+math.sin(math.radians(a))*r*K
        gd.line([(cx*K,cy*K),(x2,y2)],fill=col+(210,),width=6)
    gd.ellipse([(cx-r*.45)*K,(cy-r*.45)*K,(cx+r*.45)*K,(cy+r*.45)*K],fill=col+(230,))
    g=g.filter(ImageFilter.GaussianBlur(3)); im.paste(g,(0,0),g)
def vignette(im,col,a):
    g=Image.new('RGBA',im.size,col+(0,)); px=g.load(); W,H=im.size
    m=Image.new('L',im.size,0); md=ImageDraw.Draw(m); md.rectangle([0,0,W,H],fill=a)
    inner=Image.new('L',im.size,0); ImageDraw.Draw(inner).ellipse([W*.12,H*.12,W*.88,H*.88],fill=a)
    inner=inner.filter(ImageFilter.GaussianBlur(120)); mask=Image.eval(inner,lambda v:a-v)
    g.putalpha(mask); im.paste(g,(0,0),g)
