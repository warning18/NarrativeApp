from PIL import Image,ImageDraw,ImageFont
import numpy as np, random
from scipy import ndimage
R='/home/user/NarrativeApp/art/handoff/warriors-stills/'
def finish(n):
    a=np.array(Image.open(R+f'naga_mix/cand_{n:02d}.png').convert('RGBA'))
    # direct bright amber eyes
    for y in range(14,26):
        for x in range(26,40):
            r,g,b,al=a[y,x]
            if al and r>=190 and 120<g<200 and b<120: a[y,x,:3]=(255,196,64)
    lab,k=ndimage.label(a[...,3]>0,structure=np.ones((3,3)))
    if k>1:
        sizes=ndimage.sum(a[...,3]>0,lab,range(1,k+1)); big=1+int(np.argmax(sizes))
        for j in range(1,k+1):
            if j!=big and sizes[j-1]<=8: a[lab==j]=0
    im=Image.fromarray(a); im.save(R+f'naga_mix/finished_{n:02d}.png'); return im
picks=[1,4,12]; fin=[finish(n) for n in picks]
def fig(i): return i.crop(i.getbbox())
def stone():
    s=Image.new('RGBA',(64,64),(28,38,66,255)); d=ImageDraw.Draw(s); random.seed(3)
    for y in range(0,64,8):
        d.line([(0,y),(63,y)],fill=(20,28,52,255)); off=(y//8%2)*8
        for x in range(off,64,16): d.line([(x,y),(x,y+7)],fill=(20,28,52,255))
    for _ in range(120): s.putpixel((random.randrange(64),random.randrange(64)),(34,46,78,255))
    return s
def L(p): return fig(Image.open(R+p).convert('RGBA'))
items=[('human 43',L('human_warrior_still.png')),('old Naga',L('naga_a_hand_56_still.png')),('sea dragon #12',L('naga_dragon/finished_12.png'))]+[(f'mix #{n}',fig(f)) for n,f in zip(picks,fin)]
for n,f in items: print(n,f.size)
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',11)
S=3;CW=64;BASE=63;Wd=CW*S+24
def sheet(bg,out):
    sh=Image.new('RGB',(Wd*len(items),CW*S+22+CW+40),(24,22,32));d=ImageDraw.Draw(sh)
    for i,(n,f) in enumerate(items):
        c=bg() if callable(bg) else Image.new('RGBA',(CW,CW),bg)
        c.alpha_composite(f,((CW-f.width)//2,BASE+1-f.height)); x=i*Wd
        sh.paste(c.convert('RGB').resize((CW*S,CW*S),Image.NEAREST),(x+8,22)); sh.paste(c.convert('RGB'),(x+8,CW*S+30))
        d.text((x+8,4),f'{n} {f.size[0]}x{f.size[1]}',font=F,fill=(242,193,78))
    sh.save(out)
sheet((24,22,32,255),R+'naga_mix/lineup_dark.png'); sheet(stone,R+'naga_mix/lineup_night_stone.png')
