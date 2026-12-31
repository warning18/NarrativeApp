from PIL import Image,ImageDraw,ImageFont
import random,numpy as np
from scipy import ndimage
R='/home/user/NarrativeApp/art/handoff/warriors-stills/'
def finish(n):
    im=Image.open(R+f'naga_dragon/cand_{n:02d}.png').convert('RGBA'); a=np.array(im)
    # eyes: clear amber, calm (two small pixels each side kept)
    for y in range(17,23):
        for x in range(28,39):
            r,g,b,al=a[y,x]
            if al and r>170 and 110<g<190 and b<110: a[y,x,:3]=(236,178,62)
    # loose pixels
    lab,k=ndimage.label(a[...,3]>0,structure=np.ones((3,3)))
    if k>1:
        sizes=ndimage.sum(a[...,3]>0,lab,range(1,k+1)); big=1+int(np.argmax(sizes))
        for j in range(1,k+1):
            if j!=big and sizes[j-1]<=6: a[lab==j]=0
    out=Image.fromarray(a); out.save(R+f'naga_dragon/finished_{n:02d}.png'); return out
A=finish(0); B=finish(12)
def fig(i): return i.crop(i.getbbox())
def stone():
    s=Image.new('RGBA',(64,64),(28,38,66,255)); d=ImageDraw.Draw(s); random.seed(3)
    for y in range(0,64,8):
        d.line([(0,y),(63,y)],fill=(20,28,52,255)); off=(y//8%2)*8
        for x in range(off,64,16): d.line([(x,y),(x,y+7)],fill=(20,28,52,255))
    for _ in range(120): s.putpixel((random.randrange(64),random.randrange(64)),(34,46,78,255))
    return s
def L(p): return fig(Image.open(R+p).convert('RGBA'))
items=[('human 43',L('human_warrior_still.png')),('goblin (game 38)',L('goblin8/native64/goblin_olive_64_south.png')),('troll C (#4)',L('troll_lean/finished_C_4.png')),('old Naga (aside)',L('naga_a_hand_56_still.png')),('NEW Naga #0',fig(A)),('NEW Naga #12',fig(B))]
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
sheet((24,22,32,255),R+'naga_dragon/lineup_dark.png'); sheet(stone,R+'naga_dragon/lineup_night_stone.png')
