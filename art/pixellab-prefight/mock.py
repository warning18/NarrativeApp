"""Mock (412 wide) of the Tower pre-fight screen, today vs with PixelLab art, in the current layout (lib/screens/fight/fight_view.dart setup part): floor 11 vs angel_sentinel, dust sky. python3 art/pixellab-prefight/mock.py"""
import json
from PIL import Image,ImageDraw,ImageFont,ImageEnhance
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
A='/tmp/ui/a/';J=json.load(open('art/pixellab-prefight/jobs.json'));JS=json.load(open('art/pixellab-sheets/jobs.json'))
def raw(k):return Image.open(f'art/pixellab-prefight/raw/{k}_{len(J[k])-1}/get_image_0.png').convert('RGBA')
def sheet(k):return Image.open(f'art/pixellab-sheets/raw/{k}_{len(JS[k])-1}/get_image_0.png').convert('RGBA')
def ld(n):return Image.open(A+n+'.png').convert('RGBA')
def up(im,s):return im.resize((max(1,int(im.width*s)),max(1,int(im.height*s))),Image.NEAREST)
F=lambda s,b=False:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf' if b else '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',s)
PAPER=H('EBEDE9');GREY=H('A8B5B2');DARK=H('151D28');SLATE=H('394A50');GOLD=H('F2C14E');RED=H('A53030')
W,HT=412,780
def nine(src,w,h,c):
    im=Image.new('RGBA',(w,h),(0,0,0,0));sw,sh=src.size
    parts=lambda x0,y0,x1,y1:src.crop((x0,y0,x1,y1))
    for (sx0,sx1,dx0,dx1) in((0,c,0,c),(c,sw-c,c,w-c),(sw-c,sw,w-c,w)):
        for (sy0,sy1,dy0,dy1) in((0,c,0,c),(c,sh-c,c,h-c),(sh-c,sh,h-c,h)):
            p=parts(sx0,sy0,sx1,sy1).resize((max(1,dx1-dx0),max(1,dy1-dy0)),Image.NEAREST);im.alpha_composite(p,(dx0,dy0))
    return im
def ground_icon():
    im=Image.new('RGBA',(16,16),(0,0,0,0));p=im.load()
    for x,y,c in [(i,12,'7A4841') for i in range(2,14)]+[(i,13,'4D2B32') for i in range(1,15)]:p[x,y]=H(c)+(255,)
    def stone(x0,y0,w,h,c1,c2):
        for y in range(h):
            for x in range(w):
                p[x0+x,y0+y]=H(c2 if (y==h-1 or x==w-1) else c1)+(255,)
        for x in range(w):p[x0+x,y0-1]=H('090A14')+(255,)
    stone(2,9,5,3,'A8B5B2','577277');stone(8,8,6,4,'819796','394A50');stone(5,6,4,3,'C7CFCC','819796')
    return im
def bg(day):
    im=Image.open('/tmp/bg/fight_band2_scene.png').convert('RGB');s=max(W/im.width,HT/im.height);im=im.resize((round(im.width*s),round(im.height*s)),Image.NEAREST);x=(im.width-W)//2;im=im.crop((x,0,x+W,HT))
    im=ImageEnhance.Brightness(im).enhance(0.45);o=Image.new('RGB',im.size,H('7A4841'));return Image.blend(im,o,0.12)
def screen(art):
    im=bg(0);d=ImageDraw.Draw(im,'RGBA');y=18
    # rule chips
    chips=[('Hold the Line',H('752438'),(165,48,48),'doctrine'),('Dust',H('4D2B32'),(173,119,87),'ground')]
    x=16
    for t,fill,line,k in chips:
        w=int(d.textlength(t,font=F(13,True)))+(60 if art else 56)
        if art:
            pn=nine(Image.open('art/pixellab-pilots/round4/B_worn_edge/dark/panel_normal.png').convert('RGBA'),w,38,6);im.paste(pn,(x,y),pn);ic=up(raw('doctrine') if k=='doctrine' else ground_icon(),2);im.paste(ic,(x+8,y+3),ic);d.text((x+46,y+10),t,font=F(13,True),fill=PAPER)
        else:
            d.rounded_rectangle([x,y,x+w,y+36],18,fill=fill+(120,),outline=line+(200,));d.text((x+14,y+9),('⚖ ' if k=='doctrine' else '▲ ')+t,font=F(13,True),fill=PAPER);d.text((x+w-22,y+9),'ⓘ',font=F(13),fill=PAPER)
        x+=w+10
    y+=58
    # foe card
    ch=132
    if art:
        pn=nine(Image.open('art/pixellab-pilots/round4/B_worn_edge/dark/panel_normal.png').convert('RGBA'),W-32,ch,6);im.paste(pn,(16,y),pn)
        pl=up(ld('plate_rare'),2);im.paste(pl,(26,y+12),pl);ic=up(ld('angel'),2);im.paste(ic,(26+8,y+20),ic)
        rb=up(ld('ribbon'),1.2);im.paste(rb,(114,y+8),rb);d.text((130,y+12),'ANGEL SENTINEL',font=F(11,True),fill=PAPER)
        hp=up(sheet('hp'),1.5);im.paste(hp,(116,y+42),hp);d.text((142,y+46),'HP 34',font=F(13,True),fill=PAPER)
        sw=up(sheet('damage'),1.5);im.paste(sw,(206,y+42),sw);d.text((232,y+46),'Damage 7',font=F(13,True),fill=PAPER)
        d.text((116,y+72),'scaled to level 10',font=F(10),fill=GREY)
        for i,t in enumerate(('Ironclad','Swift')):
            xx=116+i*92;d.rounded_rectangle([xx,y+94,xx+84,y+116],6,fill=DARK+(255,),outline=SLATE);d.text((xx+10,y+98),t,font=F(11,True),fill=PAPER)
    else:
        d.rounded_rectangle([16,y,W-16,y+ch],12,fill=H('1F1C23')+(235,),outline=H('49454F'))
        ic=up(ld('angel'),2);im.paste(ic,(26,y+14),ic);d.text((100,y+14),'Angel Sentinel',font=F(16,True),fill=PAPER);d.text((100,y+44),'HP 34 · Damage 7 (scaled to level 10)',font=F(12),fill=GREY)
        for i,t in enumerate(('Ironclad','Swift')):
            xx=100+i*92;d.rounded_rectangle([xx,y+80,xx+84,y+104],12,outline=GREY);d.text((xx+12,y+85),t,font=F(11),fill=PAPER)
    y+=ch+14
    d.text((20,y),'Your equipment: +4 damage, +2 armour',font=F(12,True),fill=PAPER);y+=26
    # mana
    if art:
        g=up(raw('mana'),1.5);im.paste(g,(18,y-2),g);d.text((46,y),'Mana 4/6 · Spells: Firebolt, Frost Nova',font=F(12),fill=PAPER)
    else:d.text((20,y),'◆ Mana 4/6 · Spells: Firebolt, Frost Nova',font=F(12),fill=PAPER)
    y+=34
    d.text((20,y),'EQUIPPED DIE',font=F(10,True),fill=GREY);y+=18
    if art:
        pn=nine(Image.open('art/pixellab-pilots/round4/B_worn_edge/dark/panel_normal.png').convert('RGBA'),W-32,72,6);im.paste(pn,(16,y),pn)
        pf=ld('flame_die_face48_mix') if False else Image.open('art/pixellab-dice/handoff_mix_framed/flame_die_face48_mix_framed.png').convert('RGBA');im.paste(pf,(26,y+12),pf);d.text((88,y+16),'Ember die',font=F(14,True),fill=PAPER);d.text((88,y+40),'6 faces',font=F(11),fill=GREY)
    else:
        d.rounded_rectangle([16,y,W-16,y+64],12,fill=H('1F1C23')+(235,),outline=H('49454F'));d.text((30,y+20),'⚄',font=F(18),fill=GREY);d.text((64,y+12),'Ember die',font=F(14,True),fill=PAPER);d.text((64,y+36),'6 faces',font=F(11),fill=GREY)
    y+=(72 if art else 64)+22
    # button
    if art:
        bt=nine(Image.open('art/pixellab-pilots/round4/B_worn_edge/dark/button_normal.png').convert('RGBA'),W-32,52,4);im.paste(bt,(16,y),bt)
        vs=up(raw('versus'),1.5);im.paste(vs,(W//2-110,y+5),vs);d.text((W//2-62,y+15),'ENTER BATTLE',font=F(15,True),fill=DARK)
    else:
        d.rounded_rectangle([16,y,W-16,y+48],24,fill=H('6750A4'));d.text((W//2-72,y+14),'⚔  Enter battle',font=F(15,True),fill=(255,255,255))
    y+=64;d.text((W//2-60,y),'⏩ Quick resolve',font=F(13),fill=GREY)
    # figures at the bottom
    hero=Image.open(A+'human_mage_idle_east.png').convert('RGBA').crop((0,0,48,48));foe=ld('angel')
    fy=HT-150
    hs=up(hero,2.0);im.paste(hs,(70,fy+50),hs);fs=up(foe,3.0);im.paste(fs,(W-70-fs.width,fy+54),fs)
    if art:
        v=up(raw('versus'),2);im.paste(v,(W//2-v.width//2,fy+70),v)
    return im
a,b=screen(False),screen(True)
B=Image.new('RGB',(W*2+30,HT+30),(30,32,42));d=ImageDraw.Draw(B);B.paste(a,(6,24));B.paste(b,(W+24,24));d.text((6,4),'PRE-FIGHT today (stock Material parts)',font=F(12,True),fill='white');d.text((W+24,4),'PRE-FIGHT with PixelLab art, same layout',font=F(12,True),fill='white')
B.save('docs/art/boards/prefight-mock.png');print(B.size)
