from w import *
from p1 import kept_arts_panel2
def plaque(lay,d,cx,top,w,name,hp,num,sh,atk,aimed=False,prev=False,ally=False,big=False):
    """the figure's own black plate under its feet: name, health line, shield and the blow it will strike"""
    ph=(96 if atk is None else 140) if not big else 150
    x0=cx-w//2
    d.rectangle((x0,top,x0+w,top+ph),fill=(8,8,12),outline=GOLDB if aimed else (90,90,100),width=4 if aimed else 2)
    f=fitname(d,name,w-24,28 if not big else 34); d.text((cx,top+24),name,font=f,fill=PAPER,anchor='mm')
    bar(d,x0+12,top+46,w-24,36 if not big else 40,hp,num+('  −8' if prev else ''),prev=.16 if prev else None,fsz=26 if not big else 28)
    if atk is not None:
        y=top+98
        shield(d,x0+16,y-2,sh,s=30)
        t='▼ %d'%atk
        w2=int(d.textlength('Frappe %d'%atk,font=fp(24)))+50
        d.rectangle((x0+w-w2-12,y-8,x0+w-12,y+36),fill=INK,outline=RED,width=3)
        d.polygon([(x0+w-w2+2,y+4),(x0+w-w2+22,y+4),(x0+w-w2+12,y+22)],fill=RED)
        d.text((x0+w-w2+32,y+14),'Frappe %d'%atk,font=fp(24),fill=PAPER,anchor='lm')
    elif sh is not None:
        shield(d,x0+w-86,top+88-2,sh,s=0) if False else None
    return ph
def build(st,nf,ally,full):
    cv=Canvas(); aim=0 if nf==1 else 2
    y=112
    cv.panel(rect(0,y,W,y+74),lambda lay,d,bb,poly:(d.rectangle(bb,fill=(8,8,12)),lay.paste(HDR,(0,y+4))),ring=False); y+=74
    ArtsH=64; BTN=96
    avail=H-y-BTN-ArtsH
    Fh=int(avail*.46); Dh=int(avail*.27); Ph=avail-Fh-Dh
    s=22
    t1=y; b1=y+Fh; b2=b1+Dh; b3=b2+Ph
    L=Image.new('RGBA',(W,H),(0,0,0,0)); ld=ImageDraw.Draw(L)
    xsF={1:[360],3:[120,360,600]}[nf]
    plw=232 if nf>1 else 440
    pht=140 if nf>1 else 150
    plaque_top=b1-s-pht-6
    hz=plaque_top-int(Fh*.12)
    endpts=[]
    def foes(lay,d,bb,poly):
        lay.paste(bgcrop(W,b1+s-t1,.3),(0,t1)); floor(lay,0,0,W,b1+s,hz-20)
        fh=int((hz-t1-20)*(.82 if nf>1 else .92))
        for i in range(nf):
            n,name,hp,num,atk,sh=FOES[i]; cx=xsF[i]
            img=foe_img(n,fh); shadow(lay,cx,hz,img.width*.8,16); put(lay,img,cx,hz+6)
            d=ImageDraw.Draw(lay)
            on=(st=='held' and i==aim)
            if on: ring_at(lay,cx,hz,150,34)
            plaque(lay,d,cx,plaque_top,plw,name,hp,num,sh,atk,aimed=on,prev=on,big=(nf==1))
    cv.panel([(0,t1),(W,t1),(W,b1-s),(0,b1+s)],foes)
    # dice stage
    dcx=360
    s_die=176 if S740 else 128
    dcy=b1+s+10+s_die//2
    def dice(lay,d,bb,poly):
        calm(lay,0,b1-s,W,b2+s); d=ImageDraw.Draw(lay)
        die3(d,dcx,dcy,s_die,face='3',held=st=='held',ghost=st=='before')
        if st=='held':
            txt(d,(dcx+s_die//2+30,dcy-20),'Frappe 8',fd(44),anchor='lm'); txt(d,(dcx+s_die//2+30,dcy+24),'face 3',fs(26),fill=GREY,anchor='lm')
        else:
            txt(d,(dcx+s_die//2+30,dcy-20),'Dé d’acier',fd(38),anchor='lm'); txt(d,(dcx+s_die//2+30,dcy+24),'à lancer',fs(26),fill=GREY,anchor='lm')
        # the kept die, left of the die
        kx=dcx-s_die//2-110
        if full:
            die3(d,kx,dcy+4,64,face='6'); txt(d,(kx,dcy+58),'Gardé · Frappe 6',fd(24),shadow=False,anchor='mm'); (txt(d,(kx,dcy+84),'2 touches : reposer',fsi(22),fill=GREY,shadow=False,anchor='mm') if S740 else None)
        else:
            txt(d,(kx,dcy-4),'Gardés',fd(26),shadow=False,anchor='mm'); txt(d,(kx,dcy+26),'0 / 1',fp(24),fill=GREY,shadow=False,anchor='mm')
        fast(d,W-196,b1+s+8 if S740 else b2-s-76)
        hint(d,360,b2-s-22 if S740 else b2-s-12,HINT[st],W-30)
    cv.panel([(0,b1+s),(W,b1-s),(W,b2-s),(0,b2+s)],dice)
    # the party below: from behind, each with its own plate
    def party(lay,d,bb,poly):
        lay.paste(bgcrop(W,b3-b2+s,.34,dy=180),(0,b2-s)); 
        ptop=b3-100-6; hz2=ptop-8; floor(lay,0,0,W,b3,hz2-30)
        xsP=[180,540] if ally else [360]
        hh=hz2-(b2+s)-6
        k=min(4.2,hh/(44*.74))
        for i,cx in enumerate(xsP):
            img=(hero_img(46*k) if i==0 else ally_img(46*k)); img=img.crop((0,0,img.width,int(img.height*(.74 if i==0 else .70))))
            lay.paste(img,(int(cx-img.width/2),int(hz2-img.height+8)),img)
        d=ImageDraw.Draw(lay)
        for i,cx in enumerate(xsP):
            name,hp,num=[('Vous',1.0,'29 / 29'),('Pénitent cendré',.8,'22 / 28')][i]
            plaque(lay,d,cx,ptop,300 if ally else 440,name,hp,num,0,None)
    cv.panel([(0,b2+s),(W,b2-s),(W,b3),(0,b3)],party)
    # skills row
    cv.panel(rect(0,b3,W,b3+ArtsH),arts_row())
    bottom_buttons(cv,st)
    # the aim: from the die to the foot of the aimed foe's plate; it stops at the plate's edge
    if st=='held':
        ex=xsF[aim]; ey=plaque_top+pht+8
        d=ImageDraw.Draw(cv.im)
        a=(dcx+(0 if nf==1 else 30),dcy-s_die//2-18)
        dashed(d,a,(ex,ey+16))
        d.polygon([(ex,ey-2),(ex-16,ey+20),(ex+16,ey+20)],fill=GOLDB,outline=INK)
    return cv.im
def arts_row():
    def draw(lay,d,bb,poly):
        x0,y0,x1,y1=bb; cy=(y0+y1)//2; d.rectangle(bb,fill=(20,16,14))
        bx0=x0+16
        txt(d,(bx0,cy),'FUREUR',fp(24),fill=(200,110,60),shadow=False,anchor='lm')
        for i in range(5):
            cx=bx0+130+i*26; d.polygon([(cx,cy-10),(cx+10,cy),(cx,cy+10),(cx-10,cy)],fill=(220,120,40) if i<3 else None,outline=(220,120,40))
        x=bx0+270
        for t in ('Arc-boutement ••','Coup d’épaule ••'):
            w=int(d.textlength(t,font=fp(22)))+22
            d.rounded_rectangle((x,cy-22,x+w,cy+22),radius=22,outline=(120,100,200),width=3); d.text((x+w//2,cy),t,font=fp(22),fill=(150,130,220),anchor='mm'); x+=w+10
    return draw
CASES=[('before',1,False,False),('held',1,False,False),('held',3,True,True)]
if __name__=='__main__':
    tag='740' if S740 else '640'; os.makedirs('/tmp/r3/out',exist_ok=True)
    for i,c in enumerate(CASES):
        if not S740 and i<2: continue
        build(*c).save(f'/tmp/r3/out/P2_{i}_{tag}.png')
