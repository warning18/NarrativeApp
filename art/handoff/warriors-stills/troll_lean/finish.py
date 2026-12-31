from PIL import Image,ImageDraw,ImageFont
import random
R='/home/user/NarrativeApp/art/handoff/warriors-stills/'
SK={(87,114,139),(81,106,130),(56,80,105),(49,69,91),(67,90,114),(74,98,122),(38,55,76),(26,40,53)}
def finish(n,tusks=False):
    im=Image.open(R+f'troll_lean/cand_{n:02d}.png').convert('RGBA'); px=im.load()
    # eyes: calm pale gold instead of the white glow
    for y in range(16,24):
        for x in range(64):
            r,g,b,a=px[x,y]
            if a and min(r,g,b)>=225: px[x,y]=(226,200,140,255)
    # broken light edge, upper shoulders and forearms only
    bb=im.getbbox(); top=bb[1]
    for y in list(range(top+20,top+30))+list(range(top+34,top+46)):
        xs=[x for x in range(64) if px[x,y][3] and px[x,y][:3] in SK]
        if not xs: continue
        for k,x in enumerate((min(xs),max(xs))):
            if (y+k)%3!=0: px[x,y]=(120,154,184,255)
    if tusks:
        for (x,y) in [(29,26),(29,27),(35,26),(35,27)]: px[x,y]=(226,212,178,255)
    return im
outs={'A_1':finish(1),'B_8':finish(8),'A_1_tusks':finish(1,True)}
for k,im in outs.items(): im.save(R+f'troll_lean/finished_{k}.png')
def fig(i): return i.crop(i.getbbox())
def stone():
    s=Image.new('RGBA',(64,64),(28,38,66,255)); d=ImageDraw.Draw(s); random.seed(3)
    for y in range(0,64,8):
        d.line([(0,y),(63,y)],fill=(20,28,52,255)); off=(y//8%2)*8
        for x in range(off,64,16): d.line([(x,y),(x,y+7)],fill=(20,28,52,255))
    for _ in range(120): s.putpixel((random.randrange(64),random.randrange(64)),(34,46,78,255))
    return s
def L(p): return fig(Image.open(R+p).convert('RGBA'))
items=[('human 43',L('human_warrior_still.png')),('goblin (game 38)',L('goblin8/native64/goblin_olive_64_south.png')),('naga (game 50)',L('naga_a_hand_56_still.png')),('#8 old (aside)',L('troll_blue_FINAL_front.png')),('NEW A (#1, horns)',fig(outs['A_1'])),('NEW A + tusks',fig(outs['A_1_tusks'])),('NEW B (#8)',fig(outs['B_8']))]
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
sheet((24,22,32,255),R+'troll_lean/lineup_dark.png'); sheet(stone,R+'troll_lean/lineup_night_stone.png')
