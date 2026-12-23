from PIL import Image, ImageDraw, ImageFont
A='/home/user/NarrativeApp/assets/'
fd=lambda n,s: ImageFont.truetype(A+'fonts/IMFellEnglishSC-Regular.ttf',s)
fp=lambda s: ImageFont.truetype(A+'fonts/PixelifySans-Regular.ttf',s)
fs=lambda s: ImageFont.truetype(A+'fonts/Spectral-Italic.ttf',s)
W,H=720,1456
PAPER=(240,230,208);INK=(10,10,14);GOLD=(210,170,60);RED=(190,40,40)
base=Image.open('/tmp/mom/bar/a-ready.png').convert('RGB')
def wrap(d,t,f,w):
    out=[];cur=''
    for wd in t.split(' '):
        if d.textlength((cur+' '+wd).strip(),font=f)>w and cur: out.append(cur);cur=wd
        else: cur=(cur+' '+wd).strip()
    out.append(cur);return out
def sprite(p,h,flip=False):
    im=Image.open(A+'visuals/'+p).convert('RGBA'); k=h//im.height
    im=im.resize((im.width*k,im.height*k),Image.NEAREST)
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im
def stage(title):
    im=Image.new('RGB',(W,H),(14,14,20)); d=ImageDraw.Draw(im)
    d.text((W//2,50),title,font=fd(0,34),fill=PAPER,anchor='mm')
    # dark stair ground
    d.rectangle((0,820,W,H),fill=(22,24,30))
    for y in range(820,H,56): d.line((0,y,W,y),fill=(34,36,44),width=2)
    return im,d
# A: join
a,d=stage('LA TOUR · ÉTAGE 12')
ban=Image.open(A+'visuals/banners/clan_dominion.png').convert('RGBA'); ban=ban.resize((192,384),Image.NEAREST)
a.paste(ban,(W//2-96,110),ban)
fig=sprite('fighters/hooded_merc_idle_west.png',320,flip=True)
for x,al in ((40,70),(140,130),(250,255)):
    g=fig.copy(); g.putalpha(g.getchannel('A').point(lambda v,al=al: v*al//255)); a.paste(g,(x,520),g)
d=ImageDraw.Draw(a)
box=(60,880,W-60,1130); d.rectangle(box,fill=PAPER,outline=INK,width=4)
d.text((W//2,915),'DOMAINE DE LA LANTERNE',font=fd(0,24),fill=INK,anchor='mm')
for i,l in enumerate(wrap(d,'Un gardien de la Lanterne vous rejoint, comme promis.',fs(30),W-170)):
    d.text((W//2,975+i*42),l,font=fs(30),fill=INK,anchor='mm')
d.text((W//2,1100),'pour 3 étages',font=fp(22),fill=(90,60,10),anchor='mm')
d.rectangle((60,1190,W-60,1250),fill=INK,outline=PAPER,width=3)
d.text((W//2,1220),'Continuer',font=fp(30),fill=PAPER,anchor='mm')
d.text((20,H-30),'1 · il entre par la gauche et se range',font=fp(22),fill=(150,150,160))
# B: fight (real capture) with party panel redrawn
b=base.copy(); d=ImageDraw.Draw(b)
d.rectangle((20,610,700,830),fill=(14,14,20))
def plate(x,w,name,hp,col,turn=False,die=None,fig=None):
    d.rectangle((x,616,x+w,820),fill=(24,26,34),outline=GOLD if turn else PAPER,width=5 if turn else 3)
    d.text((x+14,640),name,font=fd(0,28),fill=PAPER,anchor='lm')
    d.rectangle((x+14,668,x+w-14,698),fill=(60,10,10)); d.rectangle((x+14,668,x+14+int((w-28)*hp),698),fill=col)
    d.text((x+w//2,683),f'{int(hp*400)} / 400' if name=='Vous' else f'{int(hp*220)} / 220',font=fp(20),fill=PAPER,anchor='mm')
    if die: 
        d.polygon([(x+w-70,722),(x+w-40,780),(x+w-100,780)],fill=(120,30,30),outline=PAPER)
        d.text((x+w-70,762),die,font=fp(22),fill=PAPER,anchor='mm')
    if turn: d.text((x+14,760),'SON TOUR',font=fp(22),fill=GOLD,anchor='lm')
    d.text((x+14,800),'⛨ 0',font=fp(20),fill=PAPER,anchor='lm')
plate(20,330,'Vous',.94,RED,die='5')
plate(370,330,'Gardien',.8,(170,70,40),turn=True,die='3')
f=sprite('fighters/hooded_merc_idle_west.png',150,flip=True)
b.paste(f,(430,280),f)   # beside the hero's place, over the foe panel's left
d.text((20,H-30),'2 · le gardien a sa plaque, son dé et son tour',font=fp(22),fill=(150,150,160))
d.rectangle((0,100,W,130),fill=None)
# C: farewell
c,d=stage('LA TOUR · ÉTAGE 15')
c.paste(ban,(W//2-96,110),ban)
fig=sprite('fighters/hooded_merc_idle_west.png',320)
for x,al in ((60,255),(200,150),(340,70)):
    g=fig.copy(); g.putalpha(g.getchannel('A').point(lambda v,al=al: v*al//255)); c.paste(g,(x,520),g)
d=ImageDraw.Draw(c)
d.rectangle(box,fill=PAPER,outline=INK,width=4)
d.text((W//2,915),'DOMAINE DE LA LANTERNE',font=fd(0,24),fill=INK,anchor='mm')
for i,l in enumerate(wrap(d,'Le gardien salue et retourne à la flamme.',fs(30),W-170)):
    d.text((W//2,975+i*42),l,font=fs(30),fill=INK,anchor='mm')
d.text((W//2,1100),'Son dé revient à la bourse',font=fp(22),fill=(90,60,10),anchor='mm')
d.rectangle((60,1190,W-60,1250),fill=INK,outline=PAPER,width=3)
d.text((W//2,1220),'Continuer',font=fp(30),fill=PAPER,anchor='mm')
d.text((20,H-30),'3 · il salue, repart par la droite',font=fp(22),fill=(150,150,160))
out=Image.new('RGB',(W*3//2+40,H//2),(0,0,0))
for i,im in enumerate((a,b,c)): out.paste(im.resize((W//2,H//2)),(i*(W//2+20),0))
out.save('/tmp/clanfx/clan-fighter-board.png'); print(out.size)
