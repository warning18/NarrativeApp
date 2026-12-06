"""Mocks (412 wide) of the Tower Stats and Gear sheets with PixelLab art, in the current layout (lib/screens/tower/tower_bookmarks.dart); the bigger hero is a mock only. python3 art/pixellab-sheets/mock.py"""
import json,math
from PIL import Image,ImageDraw,ImageFont
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
A='/tmp/ui/a/';R='art/pixellab-sheets/raw/'
J=json.load(open('art/pixellab-sheets/jobs.json'))
def raw(k):return Image.open(f'{R}{k}_{len(J[k])-1}/get_image_0.png').convert('RGBA')
def ld(n):return Image.open(A+n+'.png').convert('RGBA')
def up(im,s):return im.resize((int(im.width*s),int(im.height*s)),Image.NEAREST)
F=lambda s,b=False:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf' if b else '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',s)
BLACK=H('0F1219');SLATE=H('394A50');PAPER=H('EBEDE9');GREY=H('819796');GOLD=H('F2C14E');RED=H('A53030');DARK=H('151D28')
W=412
def panel(h,title):
    im=Image.new('RGB',(W,h),H('090A14'));d=ImageDraw.Draw(im)
    d.rounded_rectangle([6,6,W-7,h-7],8,fill=BLACK,outline=SLATE);d.text((20,14),title,font=F(20,True),fill=PAPER);d.text((W-34,14),'x',font=F(20),fill=GREY);return im,d
# ------------------------------------------------------------- stats
def stats(art):
    im,d=panel(640,'STATS' )
    vals={'STR':8,'DEX':12,'CON':10,'INT':18,'WIS':14,'PER':12,'LUCK':10,'CHA':11};icons=['stat_str','stat_dex','stat_con','stat_int','stat_wis','stat_per','stat_luck','stat_cha']
    chips=[('hp','HP 24/28',RED),('level','Level 10',PAPER),('armour','Armour 6',PAPER),('damage','Damage 9',PAPER)]
    x=18;y=52
    for k,t,c in chips:
        w=int(d.textlength(t,font=F(13,True)))+(52 if art else 40)
        d.rounded_rectangle([x,y,x+w,y+38],10 if not art else 4,outline=c if not art else SLATE,width=2 if art else 1,fill=DARK if art else None)
        if art:
            ic=up(raw(k),2);im.paste(ic,(x+6,y+3),ic);d.text((x+44,y+9),t,font=F(13,True),fill=c)
        else:
            glyph={'hp':'♥','level':'','armour':'⛉','damage':'ϟ'}[k];d.text((x+8,y+9),glyph,font=F(14),fill=c);d.text((x+(26 if glyph else 10),y+9),t,font=F(13,True),fill=c)
        x+=w+8
        if x>W-120:x=18;y+=46
    cx,cy,Rr=W//2,330,118
    if art:
        m=up(raw('medallion'),3.2);im.paste(m,(cx-m.width//2,cy-m.height//2),m)
    else:
        d.ellipse([cx-Rr-4,cy-Rr-4,cx+Rr+4,cy+Rr+4],outline=H('202E37'))
    for g in (.25,.5,.75,1):
        pts=[(cx+g*Rr*math.cos(-math.pi/2+i*math.pi/4),cy+g*Rr*math.sin(-math.pi/2+i*math.pi/4)) for i in range(8)];d.polygon(pts,outline=H('577277' if art else '394A50'))
    pts=[];names=list(vals)
    for i,k in enumerate(names):
        a=-math.pi/2+i*math.pi/4;v=vals[k]/20;pts.append((cx+v*Rr*math.cos(a),cy+v*Rr*math.sin(a)))
        ic=ld(icons[i]);ic=up(ic,1.5) if art else ic
        ix=cx+(Rr+30)*math.cos(a);iy=cy+(Rr+30)*math.sin(a);im.paste(ic,(int(ix-ic.width/2),int(iy-ic.height/2)),ic)
        d.text((int(ix-10),int(iy+ic.height/2+1)),k,font=F(9,True),fill=GREY)
    ov=Image.new('RGBA',im.size,(0,0,0,0));od=ImageDraw.Draw(ov);od.polygon(pts,fill=GOLD+(90,),outline=GOLD+(255,));im.paste(ov,(0,0),ov)
    d.text((18,500),'Nudges: 3 / 6',font=F(12,True),fill=PAPER)
    for row,(k,n) in enumerate((('stat_int',3),('stat_wis',1))):
        ic=ld(k);im.paste(ic,(18,526+row*34),ic)
        for i in range(4):
            px=54+i*18;py=534+row*34;col=GOLD if i<n else None
            pts2=[(px+6,py),(px+12,py+6),(px+6,py+12),(px,py+6)]
            if art:d.polygon(pts2,fill=col or DARK,outline=GOLD if col else GREY)
            else:d.rectangle([px,py,px+8,py+8],fill=col,outline=GOLD if col else GREY)
    return im
# ------------------------------------------------------------- gear
def gear(art,big=False):
    im,d=panel(780,'GEAR' )
    d.text((18,48),'Bag: 2 potions, 1 antidote',font=F(12,True),fill=PAPER)
    top=70;SH=500;stage=Image.new('RGB',(W-24,SH),BLACK)
    if art:
        bg=up(raw('alcove'),(W-24)/180);stage.paste(bg,(0,-130))
    hero=Image.open(A+'human_mage_idle_east.png').convert('RGBA').crop((0,0,48,48));hh=384 if big else 300;hs=hero.resize((hh,hh),Image.NEAREST)
    feet=401+int(2*hh/48) if art else 400
    stage.paste(hs,((W-24)//2-hs.width//2,feet-hh),hs)
    sd=ImageDraw.Draw(stage)
    plates={'common':'plate_common','uncommon':'plate_uncommon','rare':'plate_rare','epic':'plate_epic'}
    slots=[('Head',(W-24)//2-46,0,'helm_iron_cap','uncommon'),('Weapon',0,110,'staff_t4','rare'),('Banner',W-24-92,110,None,'slot_banner'),('Top',0,235,None,'slot_body'),('Bottom',W-24-92,235,None,'slot_legs'),('Foot',(W-24)//2-46,SH-110,'boots_worn_leather','common')]
    for name,x,y,item,kind in slots:
        if art:
            pl=up(ld(plates.get(kind,'plate_common')),1.6);stage.paste(pl,(x+14,y),pl)
            if item:ic=up(ld(item),1.5);stage.paste(ic,(x+14+32-ic.width//2,y+32-ic.height//2),ic)
            else:
                g=ld(kind);g=up(g,2);tint=Image.new('RGBA',g.size,SLATE+(255,));tint.putalpha(g.split()[3]);stage.paste(tint,(x+14+32-g.width//2,y+32-g.height//2),tint)
        else:
            sd.rounded_rectangle([x+14,y,x+14+64,y+64],8,fill=DARK,outline=PAPER if item else SLATE,width=2)
            if item:ic=up(ld(item),1.5);stage.paste(ic,(x+14+32-ic.width//2,y+32-ic.height//2),ic)
            else:sd.text((x+30,y+25),'empty',font=F(10),fill=GREY)
        sd.text((x+14+32-sd.textlength(name.upper(),font=F(9,True))/2,y+68),name.upper(),font=F(9,True),fill=GREY)
    im.paste(stage,(12,top))
    y=top+SH+10
    if art:
        fr=ld('plate_rare');fr=up(fr,1);d.rounded_rectangle([14,y,W-15,y+110],6,fill=DARK,outline=H('577277'),width=2)
    else:d.rounded_rectangle([14,y,W-15,y+110],8,outline=SLATE)
    d.text((24,y+8),'Oak Staff of Embers',font=F(15,True),fill=PAPER)
    for i,t in enumerate(('Damage +4','Int +2','Fire +1')):
        d.rounded_rectangle([24+i*86,y+44,24+i*86+78,y+68],8,outline=GREY);d.text((32+i*86,y+48),t,font=F(11),fill=PAPER)
    return im
def side(a,b,la,lb,name):
    h=max(a.height,b.height);B=Image.new('RGB',(a.width+b.width+30,h+30),(30,32,42));d=ImageDraw.Draw(B)
    B.paste(a,(6,24));B.paste(b,(a.width+24,24));d.text((6,4),la,font=F(12,True),fill='white');d.text((a.width+24,4),lb,font=F(12,True),fill='white');B.save(name)
side(stats(False),stats(True),'STATS today (stock icons, plain radar)','STATS with PixelLab art','docs/art/boards/sheets-stats-mock.png')
side(gear(False),gear(True),'GEAR today (hero 300 px)','GEAR with PixelLab art (same layout)','docs/art/boards/sheets-gear-mock.png')
side(gear(True),gear(True,True),'GEAR with art, hero 300 px','GEAR with art, BIGGER hero 384 px (x8, mock only)','docs/art/boards/sheets-gear-bigger-hero.png')
print('ok')
