"""The five animated skills' strongest frames, rebuilt from the animation's own pieces (art/handoff/new-skills). Output art/handoff/style-test/frame_<id>_{192,64,16}.png"""
import sys,numpy as np
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from PIL import Image
from build import resample,fit
N='art/handoff/new-skills/'
def L(p): return Image.open(N+p).convert('RGBA')
def canvas(w=200,h=200): return Image.new('RGBA',(w,h),(0,0,0,0))
def put(c,im,x,y): c.alpha_composite(im,(x,y)) if 0<=x and 0<=y and x+im.width<=c.width and y+im.height<=c.height else c.paste(im,(x,y),im)
def flipx(im): return im.transpose(Image.FLIP_LEFT_RIGHT)
def build(name):
    c=canvas()
    if name=='pillar':
        s=L('pillar_of_fire/pillar_fire_spiral_8f.png');f=s.crop((0,0,40,32))
        for k in range(4): c.paste(f,(80,48+k*32-12),f)
        # base glow: ring of the spiral frame 3 widened
        a=c.load()
        for y in range(152+0,176):
            for x in range(40,160):
                dx=(x-100)/60;dy=(y-164)/12
                if dx*dx+dy*dy<=1: a[x,y]=(190,119,43,255) if dx*dx+dy*dy>.55 else ((242,193,78,255) if dx*dx+dy*dy>.2 else (255,246,224,255))
        for y in range(149,153):
            for x in range(72,128): a[x,y]=(242,193,78,255) if (x+y)%3 else (207,87,60,255)
        for (x,y) in ((60,140),(140,138),(52,120),(150,118),(70,100),(132,96),(100,40)):
            for t in range(4): a[x,y-t]=(207,87,60,255)
    elif name=='sword':
        circ=L('saint_sword/light_circle_g3_full.png');sw=L('saint_sword/holy_sword_planted.png')
        cr=L('saint_sword/light_cross_1.png')
        c.paste(circ,(44,150),circ)
        part=sw.crop((0,0,48,int(127*0.6)));c.paste(part,(76,150-part.height+18),part)
        for (x,y) in ((34,112),(152,112),(62,132),(124,132)): c.paste(cr,(x,y),cr)
    elif name=='hammer':
        h=L('berserkers_hammer/hammer_huge.png').crop((24,50,72,121));h=h.resize((96,142),Image.NEAREST);c.paste(h,(52,10),h)
        c=c.crop((20,40,180,170)).resize((160,130)) if False else c
        a=c.load()
        rng=np.random.RandomState(3)
        # cracks in the floor and debris at the impact line (row ~150)
        for x0,dx in ((100,-1),(100,1)):
            x,y=x0,150
            for t in range(60):
                x+=dx*(1+rng.randint(0,2));y+=rng.randint(0,2) if t%4==0 else 0
                if 0<=x<200 and 0<=y<200:
                    for tx in range(0,3):
                        for ty in range(0,5):
                            if 0<=x+tx<200 and 0<=y+ty<200: a[x+tx,y+ty]=(129,151,150,255) if ty<3 else (87,114,119,255)
        for _ in range(40):
            x=rng.randint(24,176);y=rng.randint(126,152);a[x,y]=[(231,213,179,255),(136,75,43,255),(173,119,87,255),(207,87,60,255)][rng.randint(0,4)]
            if rng.rand()<.4: a[x+1,y]=a[x,y]
    elif name=='brush':
        b=L('ink_of_death/brush3d/brush3d_f12.png');st=L('ink_of_death/ink_stroke.png')
        c.paste(st,(12,142),st);c.paste(b,(56,6),b)
    elif name=='rain':
        from PIL import ImageDraw
        d=ImageDraw.Draw(c)
        TAN=(173,119,87,255);OUT=(21,29,40,255);GRN=(168,202,88,255);GRN2=(37,86,46,255);TIP=(168,181,178,255)
        def arrow(x,y,ln,w=7,head_down=False):
            # leaning one way: x grows by 1 every 6 rows
            pts=[(x+(t//6),y+t) for t in range(ln)]
            for (px,py) in pts:
                d.rectangle([px-1,py,px+w,py],fill=OUT)
            for (px,py) in pts:
                d.rectangle([px+1,py,px+w-2,py],fill=TAN)
            fx,fy=pts[0]
            for k in range(12):
                px,py=pts[k]
                d.rectangle([px-2,py,px+w+1,py],fill=GRN if k%4<2 else GRN2)
            tx,ty=pts[-1]
            d.rectangle([tx-1,ty,tx+w-1,ty+3],fill=TIP)
        planted=[(30,112,56),(54,100,66),(78,108,58),(102,96,70),(126,106,56),(150,100,64),(42,130,40),(114,128,40)]
        for (x,top,ln) in sorted(planted,key=lambda t:t[1]+t[2]): arrow(x,top,ln)
        for (x,top,ln) in ((46,14,60),(96,0,64),(146,22,56)): arrow(x,top,ln)
        dust=(129,151,150,255);dust2=(87,114,119,255)
        for (x,y) in ((34,160),(56,166),(78,164),(98,162),(120,166),(142,160),(46,174),(110,176)):
            d.rectangle([x,y,x+8,y+2],fill=dust);d.rectangle([x+2,y+3,x+6,y+3],fill=dust2)
    return c
if __name__=='__main__':
    names=['pillar','sword','hammer','brush','rain']
    sheet=Image.new('RGBA',(5*210,210),(30,30,30,255))
    for k,n in enumerate(names):
        c=build(n);sheet.paste(c,(k*210+5,5),c)
    sheet.save('/tmp/trs/f5_native.png')
