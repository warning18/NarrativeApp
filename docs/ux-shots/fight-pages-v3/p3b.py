from pl import *
def build(st,nf,ally,full):
    cv=Canvas(); aim=0
    y=112; BTN=96
    Dh=410 if S740 else 360
    dtop=H-BTN-Dh
    xsF={1:[360],3:[125,360,595]}[nf]
    s_die=176 if S740 else 120
    dcx=150; dcy=dtop+22+s_die//2
    top=y+74
    scn=dtop-top
    cut=top+int(scn*(.52 if S740 else .56)); s=26 if S740 else 22
    edge=lambda x: cut+s-2*s*x/W
    plw=232 if nf>1 else 400
    sz=common_sz([f[1] for f in FOES[:nf]],plw-24)
    phh=140 if nf>1 else 156
    gy=cut-s-18
    ph0=top+8
    fh=gy-(ph0+phh+12)
    fh=min(fh,230) if nf>1 else min(fh,330)
    feet=[gy for x in xsF]
    tgt=(xsF[aim],feet[aim])
    L=Image.new('RGBA',(W,H),(0,0,0,0))
    if st=='held': dashed(ImageDraw.Draw(L),(dcx,dtop+14),tgt)
    def foesc(lay,d,bb,poly):
        lay.paste(bgcrop(W,cut+s-y,.3),(0,y)); floor(lay,0,0,W,cut+s,cut-int((cut-top)*.30))
        d=ImageDraw.Draw(lay); d.rectangle((0,y,W,y+74),fill=(8,8,12)); lay.paste(HDR,(0,y+4))
        for i in range(nf):
            n,name,hp,num,atk,sh=FOES[i]; img=foe_img(n,fh)
            shadow(lay,xsF[i],int(feet[i]),img.width*.8,14); put(lay,img,xsF[i],feet[i]+4)
        if st=='held': lay.paste(L,(0,0),L)
        d=ImageDraw.Draw(lay)
        for i in range(nf):
            n,name,hp,num,atk,sh=FOES[i]; on=(st=='held' and i==aim)
            ptop=ph0
            plate(d,xsF[i],ptop,plw,name,hp,num,sh,atk,aimed=on,prev=on,sz=sz,big=(nf==1))
            if on: ring_at(lay,xsF[i],int(feet[i]),130,28)
    cv.panel([(0,y),(W,y),(W,cut-s),(0,cut+s)],foesc)
    def partysc(lay,d,bb,poly):
        lay.paste(bgcrop(W,dtop-(cut-s),.34,dy=180),(0,cut-s)); floor(lay,0,0,W,dtop,cut+int((dtop-cut)*.35))
        if st=='held': lay.paste(L,(0,0),L)
        d=ImageDraw.Draw(lay)
        xsP=[330,570] if (ally and nf>1) else ([300,560] if ally else [540])
        hzp=dtop+10
        avail=hzp-(cut+s)-phh-24
        k=min(4.4,avail/(44*.74))
        for i,cx in enumerate(xsP):
            img=(hero_img(46*k) if i==0 else ally_img(46*k)); img=img.crop((0,0,img.width,int(img.height*(.74 if i==0 else .70))))
            lay.paste(img,(int(cx-img.width/2),int(hzp-img.height)),img)
            name,hp,num=[('Vous',1.0,'29 / 29'),('Pénitent cendré',.8,'22 / 28')][i]
            plate(d,cx,int(hzp-img.height-150),224,name,hp,num,0 if i==0 else 1,None,sz=sz)
    cv.panel([(0,cut+s),(W,cut-s),(W,dtop+6),(0,dtop+6)],partysc)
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
    tag='740' if S740 else '640'
    for i,c in enumerate(CASES):
        if not S740 and i<2: continue
        build(*c).save(f'/tmp/r3/out/P3b_{i}_{tag}.png')
