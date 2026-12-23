from l import *
def xc(x0,y0,x1,y1,y): return x0+(x1-x0)*(y-y0)/(y1-y0)
def L1(pg,st):
    top,bot=112,1040
    pg.panel([(0,top),(398,top),(338,bot),(0,bot)],fighter('hero',330,st,namesz=36))
    pg.panel([(398,top),(720,top),(720,bot),(338,bot)],fighter('foe',330,st,namesz=36,barh=38))
    pg.panel([(0,bot),(470,bot),(450,1210),(0,1210)],dice(st,96))
    pg.panel([(470,bot),(720,bot),(720,1210),(450,1210)],cbar())
    pg.panel([(0,1210),(720,1210),(720,1384),(0,1384)],kept())
    pg.panel([(0,1384),(720,1384),(720,1480),(0,1480)],btns(st))
    return {'die':(235,1125),'foe':(560,430)}
def L2(pg,st):
    X=lambda y: xc(430,112,370,1384,y)
    pg.panel([(0,112),(X(112),112),(X(780),780),(0,780)],fighter('hero',400,st,namesz=36))
    pg.panel([(430,112),(720,112),(720,1384),(370,1384)],fighter('foe',400,st,namesz=34,barh=36,sprite_dx=10))
    pg.panel([(0,780),(X(780),780),(X(1040),1040),(0,1040)],dice(st,104,hintsz=20))
    pg.panel([(0,1040),(X(1040),1040),(X(1200),1200),(0,1200)],kept())
    pg.panel([(0,1200),(X(1200),1200),(X(1384),1384),(0,1384)],cbar())
    pg.panel([(0,1384),(720,1384),(720,1480),(0,1480)],btns(st))
    return {'die':(190,900),'foe':(560,520)}
def L3(pg,st):
    # wide strips, slight alternating diagonals
    Y1=lambda x: 520-30*x/720; Y2=lambda x: 930+30*x/720
    pg.panel([(0,112),(720,112),(720,int(Y1(720))),(0,int(Y1(0)))],fighter('foe',250,st,namesz=36,barh=40,plate_w=360,sprite_dx=200,floor=486,side='left'))
    pg.panel([(0,int(Y1(0))),(720,int(Y1(720))),(720,int(Y2(720))),(0,int(Y2(0)))],fighter('hero',250,st,namesz=36,plate_w=360,sprite_dx=-200,floor=900,side='right',plate_pos='bottom'))
    pg.panel([(0,int(Y2(0))),(720,int(Y2(720))),(720,1120),(0,1120)],dice(st,88,hint=True,hintsz=22))
    pg.panel([(0,1120),(720,1120),(720,1250),(0,1250)],kept())
    pg.panel([(0,1250),(720,1250),(720,1384),(0,1384)],cbar())
    pg.panel([(0,1384),(720,1384),(720,1480),(0,1480)],btns(st))
    return {'die':(360,1030),'foe':(560,300)}
def scene(st,fh):
    def draw(layer,d,bb,poly=None):
        x0,y0,x1,y1=bb; w,h=x1-x0,y1-y0
        layer.paste(bgcrop(w,h,.25),(x0,y0)); d=ImageDraw.Draw(layer)
        floor=y1-18; fh_=int(fh*YS)
        hs=hero(fh_); layer.paste(hs,(x0+60,floor-hs.height),hs)
        fs_=spr('axe_soldier',fh_); layer.paste(fs_,(x1-60-fs_.width,floor-fs_.height),fs_)
        d=ImageDraw.Draw(layer)
        plate(d,x0+10,y0+10,300,'Vous',1.0,'29 / 29',sh=0,namesz=36,barh=38)
        plate(d,x1-330,y0+10,320,'Voyou',0.76,'42 / 55' if st!='held' else '42 / 55  −8',intent='ATQ 6',sh=2,prev=.16 if st=='held' else None,namesz=36,barh=38)
    return draw
def L4(pg,st):
    pg.panel([(0,112),(720,112),(720,1000),(490,1000),(446,1170),(0,1170)],scene(st,380))
    pg.panel([(490,1000),(720,1000),(720,1384),(402,1384),(446,1170)],dice(st,112,hintsz=20))
    pg.panel([(0,1170),(446,1170),(424,1270),(0,1270)],kept())
    pg.panel([(0,1270),(424,1270),(402,1384),(0,1384)],cbar())
    pg.panel([(0,1384),(720,1384),(720,1480),(0,1480)],btns(st))
    return {'die':(610,1180),'foe':(560,420)}
def L5(pg,st):
    Yd=lambda x: 640-220*x/720
    pg.panel([(0,112),(720,112),(720,int(Yd(720))),(0,int(Yd(0)))],fighter('foe',250,st,namesz=34,barh=36,sprite_dx=150,plate_w=330,side='left',floor=440))
    pg.panel([(0,int(Yd(0))),(720,int(Yd(720))),(720,1010),(0,1010)],fighter('hero',250,st,plate_pos='bottom',namesz=34,sprite_dx=-150,plate_w=330,side='right',floor=990))
    pg.panel([(0,1010),(720,1010),(720,1170),(0,1170)],dice(st,96,hintsz=22))
    pg.panel([(0,1170),(430,1170),(400,1384),(0,1384)],kept())
    pg.panel([(430,1170),(720,1170),(720,1384),(400,1384)],cbar())
    pg.panel([(0,1384),(720,1384),(720,1480),(0,1480)],btns(st))
    return {'die':(360,1090),'foe':(560,300)}
LAYOUTS={'1':L1,'2':L2,'3':L3,'4':L4,'5':L5}
if __name__=='__main__':
    for k,fn in LAYOUTS.items():
        for st in ('before','held'): build(fn,st).save(f'/tmp/page/L{k}_{st}.png')
