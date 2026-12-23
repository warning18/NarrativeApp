from r import *
FOELIST={'one':['thug'],'two':['thug','bandit'],'three':['thug','bandit','aux'],'boss':['boss'],'ally':['thug','bandit','aux']}
def has_ally(case): return case=='ally'
def figure_foe(im,key,cx,floor,h):
    n,name,boss=FOES[key]; s=spr(n,h,flip=False,boss=boss); pasteb(im,s,cx-s.width/2,floor-s.height); return s
def figure_hero(im,cx,floor,h):
    s=hero(h); pasteb(im,s,cx-s.width/2,floor-s.height); return s
def figure_ally(im,cx,floor,h):
    s=spr('hooded_merc',h,flip=True); pasteb(im,s,cx-s.width/2,floor-s.height); return s
def brackets(d,x0,y0,x1,y1,c=GOLD,L=22,w=4):
    for (x,y,dx,dy) in ((x0,y0,1,1),(x1,y0,-1,1),(x0,y1,1,-1),(x1,y1,-1,-1)):
        d.line((x,y,x+dx*L,y),fill=c,width=w); d.line((x,y,x,y+dy*L),fill=c,width=w)
def slimbar(d,cx,y,w,hp,txt=None,shield=0,prev=None,col=RED):
    bar(d,cx-w//2,y,w,hp,col=col,h=14,txt=txt,prev=prev)
    if shield: chip(d,cx-w//2-2,y+18,f'Bouclier {shield}',BLUE,h=24)
# ---------- A: one shared scene
def dirA(im,case,top,bot,short):
    d=ImageDraw.Draw(im); stairs(im,top+6,bot-6); d=ImageDraw.Draw(im)
    frame(d,14,top+4,W-14,bot-4,slant=22)
    k=.74 if short else 1.0
    floor=bot-84*k-10
    d.line((30,floor,W-30,floor),fill=(70,70,86),width=2)
    foes=FOELIST[case]; n=len(foes)
    hh={1:300,2:240,3:190}[n]*k if case!='boss' else 400*k
    xs={1:[520],2:[455,620],3:[400,520,640]}[n]
    if case=='boss': xs=[500]
    aimed=0
    for i,(f,cx) in enumerate(zip(foes,xs)):
        s=figure_foe(im,f,cx,floor,int(hh)); d=ImageDraw.Draw(im)
        intent(d,cx-30,floor-s.height-34)
        slimbar(d,cx,floor+14,min(150,s.width+40) if n<3 else 112,.8,txt=('42' if i==aimed else None),shield=2 if i==1 else 0,prev=.25 if i==aimed else None)
        if i==aimed:
            brackets(d,cx-s.width//2-10,floor-s.height-6,cx+s.width//2+10,floor+8)
            d.text((cx,floor+48*k+6),FOES[f][1],font=fd(22),fill=PAPER,anchor='mm')
    hx=[130] if not has_ally(case) else [90,230]
    hh2=int((250 if not has_ally(case) else 200)*k)
    s=figure_hero(im,hx[0],floor,hh2); d=ImageDraw.Draw(im)
    slimbar(d,hx[0],floor+14,150 if not has_ally(case) else 112,1.0,txt='29',shield=0)
    if has_ally(case):
        s=figure_ally(im,hx[1],floor,int(190*k)); d=ImageDraw.Draw(im)
        slimbar(d,hx[1],floor+14,112,.8); die_tile(d,hx[1]-14,floor+34,26)
    return im
# ---------- B: comic page, the aimed foe grows
def panel(im,x0,y0,x1,y1,figs,bars,slant=18,bg=True):
    d=ImageDraw.Draw(im)
    if bg:
        s=bgcrop(x1-x0,y1-y0,.45)
        m=Image.new('L',s.size,0); ImageDraw.Draw(m).polygon([(slant,0),(s.width,0),(s.width-slant,s.height),(0,s.height)],fill=255)
        im.paste(s,(x0,y0),m)
    d=ImageDraw.Draw(im); frame(d,x0,y0,x1,y1,slant=slant)
def dirB(im,case,top,bot,short):
    d=ImageDraw.Draw(im)
    foes=FOELIST[case]; n=len(foes); H=bot-top-8; gap=10
    ally=has_ally(case)
    foeH=int(H*(.62 if not ally else .56)); heroH=H-foeH-gap
    y0=top+4; y1=y0+foeH; y2=y1+gap; y3=y2+heroH
    X0,X1=16,W-16
    def foebox(f,x0,y0,x1,y1,big,aimed):
        panel(im,x0,y0,x1,y1,None,None)
        h=int((y1-y0)*(.85 if big else .72)); cx=(x0+x1)//2+10
        n_,name,boss=FOES[f]; s=spr(n_,h,boss=boss); pasteb(im,s,cx-s.width/2,y1-s.height-26)
        d=ImageDraw.Draw(im); intent(d,x0+34,y0+10)
        bw=(x1-x0)-60; bar(d,x0+30,y1-24,bw,.8,h=14,txt='42' if aimed else None,prev=.25 if aimed else None)
        if aimed:
            d.text((x1-16,y0+22),name,font=fd(22),fill=PAPER,anchor='rm'); brackets(d,x0+22,y0+8,x1-8,y1-6)
    if n==1: foebox(foes[0],X0,y0,X1,y1,True,True)
    elif n==2:
        sp=int((X1-X0)*.64); foebox(foes[0],X0,y0,X0+sp,y1,True,True); foebox(foes[1],X0+sp+8,y0,X1,y1,False,False)
    else:
        sp=int((X1-X0)*.58); foebox(foes[0],X0,y0,X0+sp,y1,True,True)
        mid=(y0+y1)//2
        foebox(foes[1],X0+sp+8,y0,X1,mid-4,False,False); foebox(foes[2],X0+sp+8,mid+4,X1,y1,False,False)
    # heroes row
    if not ally:
        panel(im,X0,y2,X1,y3,None,None); s=hero(int(heroH*.8)); pasteb(im,s,X0+40,y3-s.height-12)
        d=ImageDraw.Draw(im); bar(d,X0+200,y3-40,X1-X0-230,1.0,h=16,txt='29 / 29'); d.text((X0+200,y2+30),'Vous',font=fd(26),fill=PAPER,anchor='lm')
    else:
        sp=int((X1-X0)*.56); panel(im,X0,y2,X0+sp,y3,None,None)
        s=hero(int(heroH*.78)); pasteb(im,s,X0+24,y3-s.height-12)
        d=ImageDraw.Draw(im); bar(d,X0+130,y3-34,sp-160,1.0,h=14,txt='29'); d.text((X0+130,y2+28),'Vous',font=fd(24),fill=PAPER,anchor='lm')
        panel(im,X0+sp+8,y2,X1,y3,None,None); s=spr('hooded_merc',int(heroH*.78),flip=True); pasteb(im,s,X0+sp+30,y3-s.height-12)
        d=ImageDraw.Draw(im); bar(d,X0+sp+130,y3-34,X1-X0-sp-150,.8,h=14,txt='22'); die_tile(d,X1-46,y2+10,28)
    return im
# ---------- C: two bands facing
def band(im,y0,y1,xs_figs,label=None):
    s=bgcrop(W-32,y1-y0,.45); im.paste(s,(16,y0)); d=ImageDraw.Draw(im); d.rectangle((16,y0,W-16,y1),outline=PAPER,width=4)
def dirC(im,case,top,bot,short):
    foes=FOELIST[case]; n=len(foes); ally=has_ally(case); H=bot-top-8
    fh=int(H*(.64 if case=='boss' else .56)); y0=top+4; y1=y0+fh; y2=y1+8; y3=bot-4
    band(im,y0,y1,None); band(im,y2,y3,None); d=ImageDraw.Draw(im)
    floorF=y1-30; floorH=y3-30
    hs={1:fh-60,2:fh-80,3:fh-110}[n] if case!='boss' else fh-34
    xs={1:[400],2:[300,520],3:[200,380,560]}[n]
    if case=='boss': xs=[360]
    for i,(f,cx) in enumerate(zip(foes,xs)):
        s=figure_foe(im,f,cx,floorF,int(hs)); d=ImageDraw.Draw(im)
        intent(d,cx-28,y0+10)
        bar(d,cx-70,y1-22,140,.8,h=14,txt='42' if i==0 else None,prev=.25 if i==0 else None)
        if i==0: brackets(d,cx-s.width//2-12,y0+6,cx+s.width//2+12,y1-4); d.text((cx,y1-40),FOES[f][1],font=fd(20),fill=PAPER,anchor='mm')
    hh=y3-y2-70
    figure_hero(im,150,floorH,hh); d=ImageDraw.Draw(im); bar(d,80,y3-22,140,1.0,h=14,txt='29')
    if ally:
        figure_ally(im,330,floorH,hh); d=ImageDraw.Draw(im); bar(d,260,y3-22,140,.8,h=14,txt='22'); die_tile(d,410,y2+8,28)
    return im
DIRS={'A':dirA,'B':dirB,'C':dirC}
if __name__=='__main__':
    for key,fn in DIRS.items():
        for short in (False,True):
            ims=[phone(lambda im,c,t,b,s,fn=fn: fn(im,c,t,b,s),c,short) for c in ['one','two','three','boss','ally']]
            w=int(ims[0].width*.5); h=int(ims[0].height*.5)
            s=Image.new('RGB',(w*5+40,h),(0,0,0)); 
            for i,im in enumerate(ims): s.paste(im.resize((w,h),Image.LANCZOS),(i*(w+10),0))
            s.save(f'/tmp/scenes/{key}_{"640" if short else "740"}.png')
