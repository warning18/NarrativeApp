from w import *
def rows_foes(d,x0,x1,y0,RHh,nf,st,aim,names=True):
    bx0,bx1=x0+14,x1-24
    for i in range(nf):
        n,name,hp,num,atk,sh=FOES[i]; cy=y0+i*RHh+RHh//2; on=(st=='held' and i==aim)
        if nf>1: badge(d,bx0+17,cy,i+1,on)
        nx=bx0+(44 if nf>1 else 0)
        wname=268 if nf>1 else 280
        f=fitname(d,name,wname-(44 if nf>1 else 0)); d.text((nx,cy),name,font=f,fill=PAPER,anchor='lm')
        bx=bx0+wname+10; bw=(bx1-bx)-64-132
        hpbar(d,bx,cy-19,bw,38,hp,num,prev=.16 if on else None,aimed=on)
        shield(d,bx+bw+14,cy-15,sh,s=30); chip(d,bx+bw+14+64,cy-19,'ATQ %d'%atk,h=38,f=22)
def rows_party(d,x0,x1,y0,RHh,ally):
    bx0,bx1=x0+14,x1-24
    R=[('Vous',1.0,'29 / 29',0,False)]+([('Pénitent cendré',.8,'22 / 28',0,True)] if ally else [])
    for i,(name,hp,num,sh,al) in enumerate(R):
        cy=y0+i*RHh+RHh//2
        if al:
            d.rectangle((bx0,cy-20,bx0+40,cy+20),fill=(40,40,52),outline=GREY,width=2); d.polygon([(bx0+20,cy-12),(bx0+32,cy+11),(bx0+8,cy+11)],fill=(120,30,30),outline=PAPER)
        nx=bx0+(52 if al else 0)
        f=fitname(d,name,232-(52 if al else 0)); d.text((nx,cy),name,font=f,fill=PAPER,anchor='lm')
        bx=bx0+248; bw=(bx1-bx)-64-132+60
        hpbar(d,bx,cy-19,bw,38,hp,num); shield(d,bx+bw+14,cy-15,sh,s=30)
def dice_zone(st,Dh,full,cxd=300):
    def draw(lay,d,bb,poly,L=None):
        x0,y0,x1,y1=bb
        calm(lay,x0,y0,x1,y1)
        if L is not None: lay.paste(L,(0,0),L)
        d=ImageDraw.Draw(lay)
        s=160 if Dh>=220 else 120
        cy=y0+(24 if Dh>=220 else 18)+s//2
        die3(d,cxd,cy,s,face='3',held=st=='held',ghost=st=='before')
        if st=='held':
            txt(d,(cxd+s//2+34,cy-18),'Frappe 8',fd(46),anchor='lm'); txt(d,(cxd+s//2+34,cy+24),'Dé d’acier · face 3',fs(26),fill=GREY,anchor='lm')
        else:
            txt(d,(cxd+s//2+34,cy-18),'Dé d’acier',fd(42),anchor='lm'); txt(d,(cxd+s//2+34,cy+24),'à lancer',fs(26),fill=GREY,anchor='lm')
        fast(d,x1-196,y0+14 if Dh>=220 else y1-90)
        hint(d,(x0+x1)//2,y1-(24 if Dh>=220 else 20),HINT[st],x1-x0-30)
    return draw
def kept_arts_panel2(full,KA):
    def draw(lay,d,bb,poly):
        x0,y0,x1,y1=bb; mid=y0+KA//2+4
        d.rectangle((x0,y0,x1,mid),fill=(24,36,44)); d.rectangle((x0,mid,x1,y1),fill=(20,16,14))
        band=poly_mask(poly,8).getbbox(); bx0=band[0]+16
        kept_strip(d,bx0,(y0+mid)//2,full,sz=54 if KA>=120 else 46)
        d.line((x0+10,mid,x1-10,mid),fill=(80,90,100),width=2)
        cy=(mid+y1)//2
        txt(d,(bx0,cy),'FUREUR',fp(24),fill=(200,110,60),shadow=False,anchor='lm')
        for i in range(5):
            cx=bx0+130+i*26; d.polygon([(cx,cy-10),(cx+10,cy),(cx,cy+10),(cx-10,cy)],fill=(220,120,40) if i<3 else None,outline=(220,120,40))
        x=bx0+270
        for t in ('Arc-boutement ••','Coup d’épaule ••'):
            w=int(d.textlength(t,font=fp(22)))+22
            d.rounded_rectangle((x,cy-22,x+w,cy+22),radius=22,outline=(120,100,200),width=3); d.text((x+w//2,cy),t,font=fp(22),fill=(150,130,220),anchor='mm'); x+=w+10
    return draw
def build(st,nf,ally,full):
    cv=Canvas(); RHh=60 if S740 else 54; aim=0 if nf==1 else 1
    y=112
    cv.panel(rect(0,y,W,y+74),lambda lay,d,bb,poly:(d.rectangle(bb,fill=(8,8,12)),lay.paste(HDR,(0,y+4))),ring=False); y+=74
    fb=nf*RHh+14; pb=(1+(1 if ally else 0))*RHh+14
    Dh=230 if S740 else 206; KA=132 if S740 else 116
    dtop=H-96-KA-Dh
    cv.panel(rect(0,y,W,y+fb),lambda lay,d,bb,poly: rows_foes(d,bb[0],bb[2],y+7,RHh,nf,st,aim))
    y+=fb
    avail=dtop-y-pb; S1=int(avail*(.55 if nf>1 else .64)); cut=y+S1
    s=(30 if S740 else 24)
    edge=lambda x: cut+s-2*s*x/W
    xs={1:[360],3:[130,360,590]}[nf]
    fh=int(S1*(.78 if nf>1 else .8))
    feet=[edge(x)-14 for x in xs]
    if nf==3: feet=[feet[0]-6,feet[1]-24,feet[2]-6]
    die_top=(300,dtop+24)
    tgt=(xs[aim],feet[aim])
    L=Image.new('RGBA',(W,H),(0,0,0,0))
    if st=='held': dashed(ImageDraw.Draw(L),die_top,tgt)
    def foesc(lay,d,bb,poly):
        x0,y0,x1,y1=bb
        lay.paste(bgcrop(W,y1-y0,.28),(0,y0)); floor(lay,0,0,W,int(y1+2),int(y1-int(S1*.34)))
        for i in range(nf):
            img=foe_img(FOES[i][0],fh); shadow(lay,xs[i],int(feet[i]),img.width*.8,16); put(lay,img,xs[i],feet[i]+4)
        d2=ImageDraw.Draw(lay)
        if st=='held':
            lay.paste(L,(0,0),L); ring_at(lay,xs[aim],int(feet[aim]),130,32)
            marker_down(d2,xs[aim],int(feet[aim]-fh*.98)-34)
            if nf>1: badge(d2,xs[aim],int(feet[aim]-fh*.98)-56,aim+1,True)
        elif nf>1:
            for i in range(nf): badge(d2,xs[i],int(feet[i]-fh*.98)-14,i+1,False)
    cv.panel([(0,y),(W,y),(W,cut-s),(0,cut+s)],foesc)
    def partysc(lay,d,bb,poly):
        x0,y0,x1,y1=bb
        lay.paste(bgcrop(W,y1-y0,.34,dy=180),(0,y0)); floor(lay,0,0,W,int(y1),int(y0+(y1-y0)*.55))
        if st=='held': lay.paste(L,(0,0),L)
        h2=y1-y0-s*2; k=min(4.6,h2*1.05/(44*.74))
        hero=hero_img(46*k); hero=hero.crop((0,0,hero.width,int(hero.height*.74)))
        xs2=[160,560] if ally else [360]
        lay.paste(hero,(int(xs2[0]-hero.width/2),y1-hero.height+14),hero)
        if ally:
            al=ally_img(46*k); al=al.crop((0,0,al.width,int(al.height*.70)))
            lay.paste(al,(int(xs2[1]-al.width/2),y1-al.height+14),al)
    cv.panel([(0,cut+s),(W,cut-s),(W,dtop-pb),(0,dtop-pb)],partysc)
    cv.panel(rect(0,dtop-pb,W,dtop),lambda lay,d,bb,poly: rows_party(d,bb[0],bb[2],dtop-pb+7,RHh,ally))
    def dz(lay,d,bb,poly): dice_zone(st,Dh,full)(lay,d,bb,poly,L if st=='held' else None)
    cv.panel(rect(0,dtop,W,dtop+Dh),dz)
    cv.panel(rect(0,dtop+Dh,W,H-96),kept_arts_panel2(full,KA))
    bottom_buttons(cv,st)
    return cv.im
CASES=[('before',1,False,False),('held',1,False,False),('held',3,True,True)]
if __name__=='__main__':
    tag='740' if S740 else '640'; os.makedirs('/tmp/r3/out',exist_ok=True)
    for i,c in enumerate(CASES):
        if not S740 and i<2: continue
        build(*c).save(f'/tmp/r3/out/P1_{i}_{tag}.png')
