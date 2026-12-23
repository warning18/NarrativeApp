from w import *
def tag(lay,d,cx,top,w,name,hp,num,aimed=False,prev=False,sz=26):
    """a health tag floating over a head: name, health line; a stem down to the figure"""
    f=fitname(d,name,w-16,sz)
    d.rectangle((cx-w//2,top,cx+w//2,top+76),fill=(8,8,12),outline=GOLDB if aimed else (90,90,100),width=4 if aimed else 2)
    d.text((cx,top+18),name,font=f,fill=PAPER,anchor='mm')
    bar(d,cx-w//2+8,top+36,w-16,32,hp,num+('  −8' if prev else ''),prev=.16 if prev else None,fsz=24)
    d.polygon([(cx-10,top+76),(cx+10,top+76),(cx,top+90)],fill=GOLDB if aimed else (90,90,100))
def intent_chip(d,cx,cy,n,sh):
    w=96; d.rounded_rectangle((cx-w//2,cy-20,cx+w//2,cy+20),radius=10,fill=INK,outline=RED,width=3)
    d.polygon([(cx-w//2+10,cy-8),(cx-w//2+28,cy-8),(cx-w//2+19,cy+8)],fill=RED); d.text((cx-w//2+36,cy),str(n),font=fp(28),fill=PAPER,anchor='lm')
def build(st,nf,ally,full):
    cv=Canvas(); aim=0
    y=112; BTN=96
    Dh=410 if S740 else 360
    dtop=H-BTN-Dh
    xsF={1:[360],3:[120,360,600]}[nf]
    s_die=176 if S740 else 128
    dcx=150; dcy=dtop+22+s_die//2+(0 if S740 else 0)
    tgt_fx=xsF[aim]
    sceneH=dtop-y
    hz_f=y+int(sceneH*.60)
    fh=int(sceneH*(.38 if nf>1 else .48))
    tagw=224 if nf>1 else 360
    L=Image.new('RGBA',(W,H),(0,0,0,0))
    if st=='held': dashed(ImageDraw.Draw(L),(dcx,dcy-s_die//2-10),(tgt_fx,hz_f))
    def scene(lay,d,bb,poly):
        lay.paste(bgcrop(W,dtop-y+10,.3),(0,y)); floor(lay,0,0,W,dtop,hz_f-int(fh*.1))
        d=ImageDraw.Draw(lay); d.rectangle((0,y,W,y+74),fill=(8,8,12)); lay.paste(HDR,(0,y+4))
        for i in range(nf):
            n,name,hp,num,atk,sh=FOES[i]; cx=xsF[i]; on=(st=='held' and i==aim)
            img=foe_img(n,fh); shadow(lay,cx,hz_f,img.width*.8,16); put(lay,img,cx,hz_f+6)
        if st=='held': lay.paste(L,(0,0),L)
        d=ImageDraw.Draw(lay)
        # bars over the heads, intents on the shoulders
        for i in range(nf):
            n,name,hp,num,atk,sh=FOES[i]; cx=xsF[i]; on=(st=='held' and i==aim)
            img=foe_img(n,fh); top=hz_f-img.height-110
            top=max(top,y+84)
            tag(lay,d,cx,top,tagw,name,hp,num,aimed=on,prev=on)
            intent_chip(d,min(cx+(img.width//2-10 if nf>1 else 120),W-62),hz_f-img.height//2,atk,sh)
            d.text((cx,hz_f+34),'',font=fp(20))
            if on: ring_at(lay,cx,hz_f,150,34)
        # the party, near, from behind: heads clearly small, shoulders seen; their tags over their heads
        xsP=[330,570] if (ally and nf>1) else ([300,560] if ally else [360])
        hzp=dtop+14
        k=4.8
        for i,cx in enumerate(xsP):
            img=(hero_img(46*k) if i==0 else ally_img(46*k)); img=img.crop((0,0,img.width,int(img.height*(.74 if i==0 else .70))))
            lay.paste(img,(int(cx-img.width/2),int(hzp-img.height)),img)
            name,hp,num=[('Vous',1.0,'29 / 29'),('Pénitent cendré',.8,'22 / 28')][i]
            tag(lay,d,cx,hzp-img.height-102,224,name,hp,num)
    cv.panel(rect(0,y,W,dtop+6),scene)
    def sheet(lay,d,bb,poly):
        x0,y0,x1,y1=bb
        calm(lay,x0,y0,x1,y1); d=ImageDraw.Draw(lay)
        d.rounded_rectangle((W//2-36,y0+8,W//2+36,y0+14),radius=3,fill=(90,90,104))
        if st=='held': lay.paste(L,(0,0),L); d=ImageDraw.Draw(lay)
        die3(d,dcx,dcy,s_die,face='3',held=st=='held',ghost=st=='before')
        lx=dcx+s_die//2+36
        if st=='held':
            txt(d,(lx,dcy-26),'Frappe 8',fd(54),anchor='lm'); txt(d,(lx,dcy+22),'Dé d’acier · face 3',fs(26),fill=GREY,anchor='lm')
        else:
            txt(d,(lx,dcy-26),'Dé d’acier',fd(46),anchor='lm'); txt(d,(lx,dcy+22),'à lancer',fs(26),fill=GREY,anchor='lm')
        fast(d,x1-196,y0+30)
        hy=dcy+s_die//2+(34 if S740 else 28)
        hint(d,360,hy,HINT[st],W-30)
        ky=hy+(54 if S740 else 46)
        d.line((x0+14,ky-30,x1-14,ky-30),fill=(60,66,80),width=2)
        kept_strip(d,x0+20,ky+14,full,sz=56 if S740 else 48)
        ay=ky+(80 if S740 else 68)
        d.line((x0+14,ay-34,x1-14,ay-34),fill=(60,66,80),width=2)
        txt(d,(x0+20,ay),'FUREUR',fp(24),fill=(200,110,60),shadow=False,anchor='lm')
        for i in range(5):
            cx=x0+150+i*26; d.polygon([(cx,ay-10),(cx+10,ay),(cx,ay+10),(cx-10,ay)],fill=(220,120,40) if i<3 else None,outline=(220,120,40))
        xx=x0+290
        for t in ('Arc-boutement ••','Coup d’épaule ••'):
            w=int(d.textlength(t,font=fp(22)))+22
            d.rounded_rectangle((xx,ay-22,xx+w,ay+22),radius=22,outline=(120,100,200),width=3); d.text((xx+w//2,ay),t,font=fp(22),fill=(150,130,220),anchor='mm'); xx+=w+10
    cv.panel(rect(0,dtop,W,H-BTN),sheet)
    bottom_buttons(cv,st)
    return cv.im
CASES=[('before',1,False,False),('held',1,False,False),('held',3,True,True)]
if __name__=='__main__':
    tag_='740' if S740 else '640'; os.makedirs('/tmp/r3/out',exist_ok=True)
    for i,c in enumerate(CASES):
        if not S740 and i<2: continue
        build(*c).save(f'/tmp/r3/out/P3_{i}_{tag_}.png')
