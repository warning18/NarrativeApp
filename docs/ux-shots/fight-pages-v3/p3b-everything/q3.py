from q2 import *
def sheetdraw(cv,cfg,dtop,Dh,L):
    sh=cfg['sheet']; mode=sh.get('mode','dice')
    BTN=96
    def draw(lay,d,bb,poly):
        x0,y0,x1,y1=bb
        calm(lay,x0,y0,x1,y1); d=ImageDraw.Draw(lay)
        d.rounded_rectangle((W//2-36,y0+8,W//2+36,y0+14),radius=3,fill=(90,90,104))
        if cfg.get('aimline',True) and any(f.get('aimed') for f in cfg['foes']): lay.paste(L,(0,0),L); d=ImageDraw.Draw(lay)
        if mode=='dice':
            dice=sh['dice']; n=len(dice)
            ds={1:176 if S740 else 120,2:136 if S740 else 104,3:112 if S740 else 88}[n]
            cy=y0+22+ds//2+(0 if n==1 else 20)
            xs={1:[150],2:[90+0,90+ds+22],3:[70,70+ds+16,70+2*(ds+16)]}[n]
            xs=[x+ds//2-(0 if n>1 else 0) for x in ([30,30+ds+22] if n==2 else ([20,20+ds+16,20+2*(ds+16)] if n==3 else [62]))]
            for (dd,cx) in zip(dice,xs):
                die3(d,cx,cy,ds,face=str(dd.get('face','3')),held=dd.get('state')=='held',ghost=dd.get('state')=='ghost')
                if dd.get('who'): d.text((cx,cy+ds//2+16),dd['who'],font=fp(16),fill=GREY,anchor='mm')
            lx=xs[-1]+ds//2+30
            oy=34 if n==1 else 8
            d.text((lx,cy-oy),sh.get('label','Dé d’acier'),font=fd(44 if n==1 else 34),fill=PAPER,anchor='lm')
            d.text((lx,cy-oy+36),sh.get('sub',''),font=fs(24),fill=GREY,anchor='lm')
            kept=sh.get('kept',[])
            ky=cy-oy+76
            d.text((lx,ky),'Gardés %d/%d'%(len(kept),sh.get('keepmax',1)),font=fd(24),fill=PAPER,anchor='lm')
            for i,kf in enumerate(kept): die3(d,lx+150+i*58,ky,46,face=str(kf))
            if not kept: d.text((lx+150,ky),'aucun',font=fsi(22),fill=GREY,anchor='lm')
            if sh.get('fast',True): fast(d,x1-196,y0+14)
            hy=cy+ds//2+(34 if n==1 else 66)+(0 if S740 else -6)
            if n==1 or dice[0].get('state')!='held': hint(d,360,hy,sh.get('hint',HINT['held']),W-30)
            cy2=hy+26
            if sh.get('class'): classbar(d,x0+20,cy2,W-40,sh['class'])
        elif mode=='spells':
            d.text((24,y0+40),'Sorts' if sh.get('cls')!='mage' else 'Traits',font=fd(40),fill=PAPER,anchor='lm')
            pool=sh.get('pool',(7,10)); pips(d,x1-24-10*25,y0+28,10,pool[0],(120,150,255),s=20,gap=5,shape='s'); d.text((x1-24,y0+66),'mana %d/%d'%pool,font=fp(18),fill=GREY,anchor='rm')
            yy=y0+90
            for nm,cost,note,en in [('Rugissement fracassant',3,'frappe tous · Vide',True),('Malédiction venimeuse',5,'faut 5 · empoisonne (2 x 3)',False),('Châtiment des impies',9,'faut 9 · Lumière',False)]:
                d.rounded_rectangle((24,yy,W-24,yy+(60 if S740 else 52)),radius=14,outline=(120,150,255) if en else (70,76,96),width=3,fill=(12,14,22))
                d.text((44,yy+(30 if S740 else 26)),nm,font=fd(28),fill=PAPER if en else GREY,anchor='lm'); d.text((W-44,yy+(30 if S740 else 26)),'mana %d · %s'%(cost,note),font=fp(18),fill=(120,150,255) if en else GREY,anchor='rm')
                yy+=(70 if S740 else 60)
            d.text((360,y1-24),'Appui long : voir le coût sur la réserve · touchez pour lancer',font=fs(24),fill=PAPER,anchor='mm')
        elif mode=='items':
            d.text((24,y0+40),'Objets',font=fd(40),fill=PAPER,anchor='lm')
            for i,(nm,cnt,sub) in enumerate([('Potion',2,'rend 40 % de la santé'),('Antidote',1,'guérit le poison')]):
                yy=y0+90+i*(100 if S740 else 84)
                d.rounded_rectangle((24,yy,W-24,yy+(86 if S740 else 70)),radius=14,outline=PAPER,width=3,fill=(12,14,22))
                d.text((44,yy+(30 if S740 else 24)),nm+' ×%d'%cnt,font=fd(32),fill=PAPER,anchor='lm'); d.text((44,yy+(64 if S740 else 52)),sub,font=fs(24),fill=GREY,anchor='lm')
        elif mode=='foes':
            d.text((360,y0+60),'Au tour des adversaires',font=fd(46),fill=PAPER,anchor='mm')
            d.text((360,y0+112),'Leurs dés sont jetés puis volent sous leurs barres.',font=fs(26),fill=GREY,anchor='mm')
            nfz=len(cfg['foes']); xsT={1:[360],2:[200,520],3:[125,360,595]}[nfz]
            for i,f in enumerate(cfg['foes']):
                cx=xsT[i]; die3(d,cx,y0+196,88,face=str(f.get('die',3)))
                d.text((cx,y0+262),'Frappe %s'%f.get('dieblow',''),font=fp(22),fill=PAPER,anchor='mm')
                nm=f['name'].split(',')[0]; 
                d.text((cx,y0+292),nm if len(nm)<20 else nm[:17]+'…',font=fs(22),fill=GREY,anchor='mm')
            d.text((360,y1-24),'Touchez le plateau pour passer le tour des adversaires.',font=fs(24),fill=PAPER,anchor='mm')
    cv.panel(rect(0,dtop,W,H-BTN),draw)
def bottom(cv,cfg):
    b=cfg.get('buttons','held')
    if b in ('before','held'): cv.panel(rect(0,H-96,W,H),btns(b)); return
    def draw(lay,d,bb,poly):
        x0,y0,x1,y1=bb; cy=(y0+y1)//2; d.rectangle(bb,fill=(14,14,20))
        d.rectangle((x0+16,y0+12,x0+88,y1-12),outline=PAPER,width=3)
        d.rectangle((x0+104,y0+12,x1-16,y1-12),outline=GREY,width=3); d.text(((x0+104+x1-16)//2,cy),'Lancement…' if b=='wait' else 'Au tour des adversaires',font=fp(30),fill=GREY,anchor='mm')
    cv.panel(rect(0,H-96,W,H),draw)
def popin(cv,p,top,dtop):
    im=cv.im; ov=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(ov).rectangle((0,top,W,H-96),fill=(0,0,0,150)); im.paste(ov,(0,0),ov)
    d=ImageDraw.Draw(im); w=600; hh=p.get('h',400); x0=(W-w)//2; y0=max(top+30,(top+dtop)//2-hh//2)
    col=p.get('col',GOLD)
    d.rounded_rectangle((x0,y0,x0+w,y0+hh),radius=20,fill=(36,31,43),outline=col,width=4)
    if p['kind']=='one':
        icon(d,x0+28,y0+28,p['eff'],p.get('badge'),s=64)
        d.text((x0+110,y0+44),p['title'],font=fd(36),fill=col,anchor='lm'); d.text((x0+110,y0+84),p['sub'],font=fs(24),fill=GREY,anchor='lm')
        yy=y0+130
        for ln in p['body']:
            d.text((x0+28,yy),ln,font=fs(26),fill=PAPER,anchor='lm'); yy+=36
    else:
        d.text((x0+28,y0+44),p['title'],font=fd(34),fill=PAPER,anchor='lm'); yy=y0+96
        for eff,nm,rule in p['rows']:
            icon(d,x0+28,yy,eff,p['badges'].get(eff),s=44); d.text((x0+92,yy+12),nm,font=fd(28),fill=TINT[eff],anchor='lm'); d.text((x0+92,yy+40),rule,font=fs(21),fill=PAPER,anchor='lm'); yy+=76
    d.text((x0+w//2,y0+hh-28),'Touchez ailleurs pour fermer.',font=fsi(22),fill=GREY,anchor='mm')
import q2
q2.sheetdraw=sheetdraw; q2.bottom=bottom; q2.popin=popin
