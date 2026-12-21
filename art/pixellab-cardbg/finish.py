"""Card backgrounds: tone to the ink family, clean the die's centre, parchment+chevron by code, emblem test board, 8-bit PNGs. python3 art/pixellab-cardbg/finish.py"""
import numpy as np,colorsys
from PIL import Image,ImageDraw,ImageFont
R='art/pixellab-cardbg/raw/';O='art/handoff/card-backgrounds/';T='assets/visuals/tower_cards/'
def load(k):return Image.open(R+k+'.png').convert('RGB')
def tone(im,sat=0.55,val=0.95):
    a=np.array(im).astype(float)/255;out=a.copy()
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            h,s,v=colorsys.rgb_to_hsv(*a[y,x]);out[y,x]=colorsys.hsv_to_rgb(h,s*sat,v*val)
    return Image.fromarray((out*255).astype('uint8'))
def save_p8(im,path):
    a=np.array(im.convert('RGBA'));flat=a.reshape(-1,4);u,inv=np.unique(flat,axis=0,return_inverse=True)
    if len(u)>256:
        q=im.convert('RGB').quantize(255,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE);q.save(path,optimize=True);return
    pal=Image.new('P',im.size);pal.putpalette([c for px in u for c in px[:3]]+[0]*(768-3*len(u)));pal.putdata(inv.reshape(-1).tolist());pal.save(path,optimize=True)
bg={}
bg['skill']=load('skill_0')
bg['gear']=tone(load('gear_1'),0.5,0.85)
bg['potion']=load('potion_1')
d=np.array(load('die_0')).copy()
ring=np.concatenate([d[38:40,20:40].reshape(-1,3),d[52:54,20:40].reshape(-1,3)]);med=np.median(ring,axis=0).astype('uint8')
d[40:54,20:38]=d[40:54,52:70];bg['die']=tone(Image.fromarray(d),0.6,0.95)
bg['spell']=tone(load('spell_0'),0.45,0.85)
bg['purse']=tone(load('purse_0'),0.7,0.92)
# upgrade: the parchment with a broad ^ chevron inked behind the emblem
up=bg['skill'].copy();dr=ImageDraw.Draw(up)
INK=(190,176,138);EDGE=(150,138,104)
cx,cy=48,32
for dy,(col) in ((0,INK),):
    pass
def chevron(dr,off,col,th=8):
    pts=[(cx-26,cy+10+off),(cx,cy-14+off),(cx+26,cy+10+off),(cx+26,cy+10+th+off),(cx,cy-14+th+off),(cx-26,cy+10+th+off)]
    dr.polygon(pts,fill=col)
chevron(dr,0,EDGE,10);chevron(dr,1,INK,8)          # a stamped chevron with a darker edge
chevron(dr,14,INK,6)                                  # a second, smaller bar underneath
bg['skill_upgrade']=up
for k,im in bg.items():save_p8(im,f'{O}card_bg_{k}.png')
# emblem board
def key_emblem(n):
    im=Image.open(T+n+'.png').convert('RGBA');a=np.array(im);m=((a[...,:3]==[0xE7,0xE1,0xCD]).all(2))|((a[...,:3]==[0xC9,0xC2,0xA6]).all(2));a[m,3]=0;return Image.fromarray(a)
f=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',11)
rows=[('skill','skill_none','Improvised Strike on skill'),('skill_upgrade','skill_fire','Cinnabar Blot on skill_upgrade'),('gear','loot_equipment','Warforged Claymore on gear'),('potion','loot_item','flask on potion'),('die','die','dice on die'),('spell','spell_damage','spell damage on spell'),('purse','loot_money','purse on purse')]
S=2
B=Image.new('RGB',(len(rows)*(96*S+12),2*(64*S+22)),(30,30,40));dd=ImageDraw.Draw(B)
for i,(k,e,l) in enumerate(rows):
    x=i*(96*S+12)+6
    im=Image.open(f'{O}card_bg_{k}.png').convert('RGBA');B.paste(im.resize((96*S,64*S),Image.NEAREST),(x,18));dd.text((x,2),k,font=f,fill='white')
    c=im.copy();c.alpha_composite(key_emblem(e));B.paste(c.resize((96*S,64*S),Image.NEAREST),(x,64*S+40));dd.text((x,64*S+24),l,font=f,fill=(168,181,178))
B.save('docs/art/boards/card-backgrounds.png');print(B.size)
