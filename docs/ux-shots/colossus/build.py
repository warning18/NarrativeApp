import sys; sys.path.insert(0,'/tmp/colw')
from col import *
CFG={
 'v1':dict(plate='tower',hero_x=252,die=(180,706),hp=(150,66,150),blow=(306,62),title='V1 · Void Sovereign (Tower, floor 30)'),
 'v2':dict(plate='descent',hero_x=84,die=(150,706),hp=(214,138,124),blow=(176,134),title='V2 · Titan (Descent, depth 24)'),
}
def base(v,H,state):
    c=CFG[v]; im=plate(c['plate'],H); d=ImageDraw.Draw(im)
    feet=548 if v=='v1' else 546
    hw,hh=hero(im,c['hero_x'],feet)
    return im,d,c,feet,hh
def giant_hp(d,c,frac,hot=False,num='195'):
    x,y,w=c['hp']
    line(d,x,y,w,frac)
    text(d,(x+w/2,y-10),num,10,anchor='mm')
    blow_icon(d,c['blow'][0],c['blow'][1],12,hot=hot)
def hero_hp(d,c,feet,hh,frac=1.0,extra=False):
    x=c['hero_x']; y=feet-hh-9
    line(d,x-20,y,40,frac,h=3)
    text(d,(x,y-8),'29',9,anchor='mm')
    if extra:  # shield 2 + burn, only when there are any
        sx=x+26
        d.polygon([(sx*K,(y-3)*K),((sx+8)*K,(y-3)*K),((sx+8)*K,(y+4)*K),((sx+4)*K,(y+9)*K),(sx*K,(y+4)*K)],outline=PAPER,fill=(40,56,70),width=2)
        text(d,(sx+4,y+2),'2',8,anchor='mm')
        d.ellipse([(sx+12)*K,(y-3)*K,(sx+20)*K,(y+6)*K],fill=(236,120,40),outline=(8,8,12),width=2)
def frame(v,H,n):
    im,d,c,feet,hh=base(v,H,n)
    dx,dy=c['die']; dy=dy+ (H-800)/1 if H!=800 else dy
    if H==640: dy=606
    statusbar(d)
    frac=1.0
    if n==4: frac=.94
    if n>=5: frac=.94
    giant_hp(d,c,frac,hot=(n==5))
    hero_hp(d,c,feet,hh,extra=(n>=5))
    if n==0: die(im,d,dx,dy,face=None,dim=True)
    if n==1:
        die(im,d,dx,dy,face=5); btn(d,dx-72,dy,'reroll','2'); btn(d,dx+72,dy,'keep',None)
    if n==2:
        die(im,d,dx,dy,face=5,glow=True,ring=True)
        for i,a in enumerate((230,160,90)):
            yy=dy-46-i*12
            d.line([((dx-9)*K,(yy+5)*K),(dx*K,(yy-3)*K),((dx+9)*K,(yy+5)*K)],fill=(236,196,92),width=4)
        btn(d,dx-72,dy,'reroll','2',on=False); btn(d,dx+72,dy,'keep',None,on=False)
    if n==3:
        # in flight, half way, trail
        for i,t in enumerate((.1,.25,.45)):
            yy=dy-(dy-340)*t
            die(im,d,dx,yy,face=5,glow=(i==2),size=56-i*0 if i==2 else 44,dim=(i<2))
    if n==4:
        gx,gy=(205,300) if v=='v1' else (178,300)
        burst(im,gx,gy,70); text(d,(gx,gy-60),'-12',30,fill=(255,236,150),anchor='mm')
        giant_hp(d,c,.94)
        die(im,d,dx,dy,face=None,dim=True)
    if n==5:
        if v=='v1':
            g=Image.new('RGBA',im.size,(0,0,0,0)); gd=ImageDraw.Draw(g)
            gd.polygon([(60*K,0),(300*K,0),(330*K,560*K),(40*K,560*K)],fill=(0,0,0,70)); im.paste(g,(0,0),g)
        else:
            g=Image.new('RGBA',im.size,(0,0,0,0)); gd=ImageDraw.Draw(g)
            gd.ellipse([(-60)*K,(380)*K,(260)*K,(620)*K],fill=(0,0,0,90)); g=g.filter(ImageFilter.GaussianBlur(30)); im.paste(g,(0,0),g)
        vignette(im,(190,20,20),50)
        text(d,(c['hero_x'],feet-hh-34),'-6',26,fill=(255,120,110),anchor='mm')
        die(im,d,dx,dy,face=None,dim=True)
    if n==6:
        # tap the hero: a small ring of icons around him (potion, spell, leave)
        cx,cy=c['hero_x'],feet-hh/2
        for ang,gl,lab in ((200,'potion','x2'),(270,'spell',''),(340,'leave','')):
            ax=cx+math.cos(math.radians(ang))*58; ay=cy+math.sin(math.radians(ang))*58
            d.ellipse([(ax-17)*K,(ay-17)*K,(ax+17)*K,(ay+17)*K],fill=(14,14,20),outline=PAPER,width=3)
            if gl=='potion':
                d.polygon([((ax-3)*K,(ay-9)*K),((ax+3)*K,(ay-9)*K),((ax+3)*K,(ay-3)*K),((ax+8)*K,(ay+7)*K),((ax-8)*K,(ay+7)*K),((ax-3)*K,(ay-3)*K)],fill=(210,60,70),outline=PAPER)
                text(d,(ax+14,ay+14),lab,9,anchor='mm')
            if gl=='spell':
                for a2 in range(0,360,72):
                    d.line([(ax*K,ay*K),((ax+9*math.cos(math.radians(a2)))*K,(ay+9*math.sin(math.radians(a2)))*K)],fill=(150,200,255),width=4)
            if gl=='leave':
                d.line([((ax-8)*K,(ay)*K),((ax+8)*K,(ay)*K)],fill=PAPER,width=4); d.polygon([((ax+8)*K,(ay-6)*K),((ax+14)*K,(ay)*K),((ax+8)*K,(ay+6)*K)],fill=PAPER)
        text(d,(cx,feet+22),'tap or long press: potion · spell · leave',9,anchor='mm',bold=False)
        die(im,d,dx,dy,face=5)
    if n==7:
        # two dice, an ally beside the hero
        ax=c['hero_x']+ (44 if v=='v1' else 46) * (1 if v=='v2' else -1)
        a=Image.open(HERO).convert('RGBA'); a=a.resize((a.width*4,a.height*4),Image.NEAREST)
        a=a.point(lambda p:int(p*.8)); im.paste(a,(int(ax*K-a.width/2),int(feet*K-a.height)),a)
        line(d,ax-14,feet-68-9,28,.8,h=3,col=(80,200,120))
        die(im,d,dx-38,dy,face=5,size=48); die(im,d,dx+38,dy,face=3,size=48,ring=True)
        btn(d,dx-100,dy,'reroll','1'); btn(d,dx+100,dy,'keep')
    return im
def strip(v,H,ns,name):
    ims=[frame(v,H,n) for n in ns]
    W,Hh=ims[0].size; s=.5
    out=Image.new('RGB',(int((W*s+8)*len(ims)+8),int(Hh*s)+40),(22,22,26)); d=ImageDraw.Draw(out)
    labels=['ready: tap the die','rolled: Reroll (2) / Keep','kept: glows, swipe up (or tap again)','swipe: the die flies','the blow lands','the giant strikes','tap the hero: potion, spell, leave','two dice + an ally']
    for i,(n,im) in enumerate(zip(ns,ims)):
        out.paste(im.resize((int(W*s),int(Hh*s)),Image.NEAREST),(8+i*(int(W*s)+8),32))
        d.text((8+i*(int(W*s)+8),10),f'{CFG[v]["title"][:2]} {labels[n]}',fill=(235,235,235))
    out.save(name); return out
if __name__=='__main__':
    os.makedirs('/tmp/colout',exist_ok=True)
    for v in ('v1','v2'):
        strip(v,800,[0,1,2,3,4,5,6,7],f'/tmp/colout/colossus-{v}-360x800.png')
        frame(v,640,0).save(f'/tmp/colout/colossus-{v}-ready-360x640.png')
        frame(v,800,1).save(f'/tmp/colout/colossus-{v}-rolled-full.png')
    print('done')
