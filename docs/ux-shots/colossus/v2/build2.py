import sys; sys.path.insert(0,'/tmp/colw')
from col import *
CFG={
 'titan':dict(plate='descent',title='Descent · Titan',hero_x=122,feet=550,hp=(200,62,100),blow=(306,57),die_x=180),
 'statue':dict(plate='tower',title='Tower · crumbling statue',hero_x=90,feet=552,hp=(150,22,120),blow=(276,17),die_x=180),
}
DOT_B=(70,140,235); DOT_O=(238,140,40)
def dots(d,x,y,blue,orange):
    for row,(n,col) in enumerate(((blue,DOT_B),(orange,DOT_O))):
        for i in range(n):
            cx=x+i*8; cy=y+row*8
            d.ellipse([(cx-3)*K,(cy-3)*K,(cx+3)*K,(cy+3)*K],fill=col,outline=(8,8,12),width=2)
def build(v,H,n,hero_scale=2):
    c=CFG[v]; t=top(H)
    im=plate(c['plate'],H); d=ImageDraw.Draw(im)
    feet=c['feet']+t
    hw,hh=hero(im,c['hero_x'],feet,scale=hero_scale)
    statusbar(d)
    gx,gy,gw=c['hp']; gy+=t
    hy=feet-hh-8
    frac=.94 if n>=4 else 1.0
    line(d,gx,gy,gw,frac)
    blow_icon(d,c['blow'][0],c['blow'][1]+t-1,12,hot=(n==5))
    dots(d,gx+3,gy+10,2,2 if n<5 else 3)
    hxx=c['hero_x']+10
    line(d,hxx,hy,92,1.0 if n<5 else .78)
    text(d,(hxx-8,hy+1),'29' if n<5 else '23',9,anchor='rm')
    dots(d,hxx+3,hy+10,1,0 if n<5 else 1)
    dy=feet+(H-feet)*0.5+4
    dx=c['die_x']
    if n==0: die(im,d,dx,dy,face=None,dim=True)
    if n==1: die(im,d,dx,dy,face=5); btn(d,dx-72,dy,'reroll','2'); btn(d,dx+72,dy,'keep')
    if n==2:
        die(im,d,dx,dy,face=5,glow=True,ring=True)
        for i in range(3):
            yy=dy-46-i*12
            d.line([((dx-9)*K,(yy+5)*K),(dx*K,(yy-3)*K),((dx+9)*K,(yy+5)*K)],fill=GOLD,width=4)
        btn(d,dx-72,dy,'reroll','2',on=False); btn(d,dx+72,dy,'keep',on=False)
    if n==3:
        top_y=gy+190
        for i,tt in enumerate((.1,.25,.5)):
            yy=dy-(dy-top_y)*tt
            die(im,d,dx,yy,face=5,glow=(i==2),size=56 if i==2 else 44,dim=(i<2))
    if n==4:
        bx,by=(176,gy+140) if v=='titan' else (180,gy+150)
        burst(im,bx,by,70); text(d,(bx,by-62),'-12',30,fill=(255,236,150),anchor='mm')
        die(im,d,dx,dy,face=None,dim=True)
    if n==5:
        g=Image.new('RGBA',im.size,(0,0,0,0)); gd=ImageDraw.Draw(g)
        gd.ellipse([(-80)*K,(300+t)*K,(260)*K,(600+t)*K],fill=(0,0,0,100)); g=g.filter(ImageFilter.GaussianBlur(34)); im.paste(g,(0,0),g)
        vignette(im,(190,20,20),50)
        text(d,(c['hero_x'],hy-12),'-6',24,fill=(255,120,110),anchor='mm')
        die(im,d,dx,dy,face=None,dim=True)
    if n==6:
        cx,cy=c['hero_x'],feet-hh/2
        for ang,gl in ((200,'potion'),(270,'spell'),(340,'leave')):
            ax=cx+math.cos(math.radians(ang))*58; ay=cy+math.sin(math.radians(ang))*58
            d.ellipse([(ax-17)*K,(ay-17)*K,(ax+17)*K,(ay+17)*K],fill=(14,14,20),outline=PAPER,width=3)
            if gl=='potion':
                d.polygon([((ax-3)*K,(ay-9)*K),((ax+3)*K,(ay-9)*K),((ax+3)*K,(ay-3)*K),((ax+8)*K,(ay+7)*K),((ax-8)*K,(ay+7)*K),((ax-3)*K,(ay-3)*K)],fill=(210,60,70),outline=PAPER)
            if gl=='spell':
                for a2 in range(0,360,72): d.line([(ax*K,ay*K),((ax+9*math.cos(math.radians(a2)))*K,(ay+9*math.sin(math.radians(a2)))*K)],fill=(150,200,255),width=4)
            if gl=='leave':
                d.line([((ax-8)*K,ay*K),((ax+8)*K,ay*K)],fill=PAPER,width=4); d.polygon([((ax+8)*K,(ay-6)*K),((ax+14)*K,ay*K),((ax+8)*K,(ay+6)*K)],fill=PAPER)
        die(im,d,dx,dy,face=5)
    if n==7:
        ax=c['hero_x']+46
        a=Image.open(HERO).convert('RGBA'); a=a.resize((a.width*4,a.height*4),Image.NEAREST).point(lambda p:int(p*.85))
        im.paste(a,(int(ax*K-a.width/2),int(feet*K-a.height)),a)
        line(d,ax-14,hy+1,28,.8,h=3,col=(80,200,120))
        die(im,d,dx-38,dy,face=5,size=48); die(im,d,dx+38,dy,face=3,size=48,ring=True)
        btn(d,dx-100,dy,'reroll','1'); btn(d,dx+100,dy,'keep')
    return im
LAB=['ready: tap the die','rolled: Reroll (2) / Keep','kept: glows, swipe up (or tap again)','swipe: the die flies','the blow lands','the giant strikes','tap the hero: potion, spell, leave','two dice + an ally']
def strip(v,H,ns,name,s=.5):
    ims=[build(v,H,n) for n in ns]; W,Hh=ims[0].size
    out=Image.new('RGB',(int((W*s+8)*len(ims)+8),int(Hh*s)+40),(22,22,26)); d=ImageDraw.Draw(out)
    for i,(n,im) in enumerate(zip(ns,ims)):
        out.paste(im.resize((int(W*s),int(Hh*s)),Image.NEAREST),(8+i*(int(W*s)+8),32)); d.text((8+i*(int(W*s)+8),10),f'{CFG[v]["title"]} · {LAB[n]}',fill=(235,235,235))
    out.save(name)
if __name__=='__main__':
    os.makedirs('/tmp/colout2',exist_ok=True)
    for v in CFG:
        strip(v,800,[0,1,2,3,4,5,6,7],f'/tmp/colout2/{v}-360x800.png')
        build(v,640,0).save(f'/tmp/colout2/{v}-ready-360x640.png'); build(v,640,1).save(f'/tmp/colout2/{v}-rolled-360x640.png')
        build(v,800,1).save(f'/tmp/colout2/{v}-rolled-full.png')
        fr=[build(v,800,n).resize((360,800),Image.NEAREST) for n in (0,1,2,3,4,5,0)]
        fr[0].save(f'/tmp/colout2/{v}-one-round.gif',save_all=True,append_images=fr[1:],duration=[900,900,900,500,700,900,900],loop=0,optimize=True)
    print('done')
