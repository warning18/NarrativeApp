from pl import *
from p2 import arts_row
def build(st,nf,ally,full):
    cv=Canvas(); aim=0 if nf==1 else 2
    y=112
    cv.panel(rect(0,y,W,y+74),lambda lay,d,bb,poly:(d.rectangle(bb,fill=(8,8,12)),lay.paste(HDR,(0,y+4))),ring=False); y+=74
    ArtsH=64; BTN=96
    avail=H-y-BTN-ArtsH
    Fh=int(avail*.45); Dh=int(avail*.26); Ph=avail-Fh-Dh
    s=22
    t1=y; b1=y+Fh; b2=b1+Dh; b3=b2+Ph
    xsF={1:[360],3:[120,360,600]}[nf]
    plw=232 if nf>1 else 440
    sz=common_sz([f[1] for f in FOES[:nf]],plw-24)
    ptop=t1+10; phh=140 if nf>1 else 156
    hz=b1-s-14
    s_die=176 if S740 else 128
    dcx=360; dcy=b1+s+10+s_die//2
    fh_all=hz-(ptop+phh+16)
    fh=min(fh_all,300) if nf>1 else min(fh_all,420)
    feet=hz
    def foes(lay,d,bb,poly):
        lay.paste(bgcrop(W,b1+s-t1,.3),(0,t1)); floor(lay,0,0,W,b1+s,hz-int(fh*.12))
        d=ImageDraw.Draw(lay)
        for i in range(nf):
            n,name,hp,num,atk,sh=FOES[i]; cx=xsF[i]; on=(st=='held' and i==aim)
            img=foe_img(n,fh); shadow(lay,cx,hz,img.width*.8,16); put(lay,img,cx,hz+6)
            if on: ring_at(lay,cx,hz,150,34)
        d=ImageDraw.Draw(lay)
        for i in range(nf):
            n,name,hp,num,atk,sh=FOES[i]; on=(st=='held' and i==aim)
            plate(d,xsF[i],ptop,plw,name,hp,num,sh,atk,aimed=on,prev=on,sz=sz,big=(nf==1))
    cv.panel([(0,t1),(W,t1),(W,b1-s),(0,b1+s)],foes)
    def dice(lay,d,bb,poly):
        calm(lay,0,b1-s,W,b2+s); d=ImageDraw.Draw(lay)
        die3(d,dcx,dcy,s_die,face='3',held=st=='held',ghost=st=='before')
        if st=='held':
            txt(d,(dcx+s_die//2+30,dcy-20),'Frappe 8',fd(44),anchor='lm'); txt(d,(dcx+s_die//2+30,dcy+24),'face 3',fs(26),fill=GREY,anchor='lm')
        else:
            txt(d,(dcx+s_die//2+30,dcy-20),'Dé d’acier',fd(38),anchor='lm'); txt(d,(dcx+s_die//2+30,dcy+24),'à lancer',fs(26),fill=GREY,anchor='lm')
        kx=dcx-s_die//2-110
        if full:
            die3(d,kx,dcy+4,64,face='6'); txt(d,(kx,dcy+58),'Gardé · Frappe 6',fd(24),shadow=False,anchor='mm')
            if S740: txt(d,(kx,dcy+84),'2 touches : reposer',fsi(22),fill=GREY,shadow=False,anchor='mm')
        else:
            txt(d,(kx,dcy-4),'Gardés',fd(26),shadow=False,anchor='mm'); txt(d,(kx,dcy+26),'0 / 1',fp(24),fill=GREY,shadow=False,anchor='mm')
        fast(d,W-196,b1+s+8 if S740 else b2-s-76)
        hint(d,360,b2-s-22 if S740 else b2-s-12,HINT[st],W-30)
    cv.panel([(0,b1+s),(W,b1-s),(W,b2-s),(0,b2+s)],dice)
    def party(lay,d,bb,poly):
        lay.paste(bgcrop(W,b3-b2+s,.34,dy=180),(0,b2-s))
        pw=300 if ally else 440
        ptop2=b3-148-4; hz2=ptop2-6; floor(lay,0,0,W,b3,hz2-30)
        xsP=[180,540] if ally else [360]
        hh=hz2-(b2+s)-6; k=min(4.2,hh/(44*.74))
        for i,cx in enumerate(xsP):
            img=(hero_img(46*k) if i==0 else ally_img(46*k)); img=img.crop((0,0,img.width,int(img.height*(.74 if i==0 else .70))))
            lay.paste(img,(int(cx-img.width/2),int(hz2-img.height+8)),img)
        d=ImageDraw.Draw(lay)
        for i,cx in enumerate(xsP):
            name,hp,num=[('Vous',1.0,'29 / 29'),('Pénitent cendré',.8,'22 / 28')][i]
            d.rectangle((cx-pw//2,ptop2,cx+pw//2,ptop2+148),fill=(8,8,12),outline=(90,90,100),width=2)
            d.text((cx,ptop2+24),name,font=fd(sz),fill=PAPER,anchor='mm')
            bar(d,cx-pw//2+12,ptop2+46,pw-24,36,hp,num,fsz=26)
            shield(d,cx-30,ptop2+98,0 if i==0 else 1,s=30)
    cv.panel([(0,b2+s),(W,b2-s),(W,b3),(0,b3)],party)
    cv.panel(rect(0,b3,W,b3+ArtsH),arts_row())
    bottom_buttons(cv,st)
    if st=='held':
        d=ImageDraw.Draw(cv.im)
        ex=xsF[aim]; a=(dcx+(0 if nf==1 else 36),dcy-s_die//2-18)
        # ends on the ground ring under the foe (never over a plate: the plates are above the heads)
        dashed(d,a,(ex,hz+14))
    return cv.im
CASES=[('before',1,False,False),('held',1,False,False),('held',3,True,True)]
if __name__=='__main__':
    tag='740' if S740 else '640'; os.makedirs('/tmp/r3/out',exist_ok=True)
    for i,c in enumerate(CASES):
        if not S740 and i<2: continue
        build(*c).save(f'/tmp/r3/out/P2b_{i}_{tag}.png')
