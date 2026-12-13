"""Heal aura (redraw): thin soft falling streaks, low density, drawn by code in the strip's three tones (PixelLab returned only a floor ellipse for this subject). 9 frames of 96x96, frame 0 the still, loops (period 9). art/handoff/auras/fx_aura_heal.png (the old one is kept as fx_aura_heal_old.png)."""
import random,shutil,os
from PIL import Image,ImageDraw
D=(0x68,0x9C,0x3E,255);M=(0xA7,0xC9,0x57,255);L=(0xE2,0xE4,0xAF,255)
O='art/handoff/auras/'
if not os.path.exists(O+'fx_aura_heal_old.png'):shutil.copy(O+'fx_aura_heal.png',O+'fx_aura_heal_old.png')
random.seed(12)
# streaks: x, start offset, length, speed per frame 9..12 (period 9 so speed*9 = travel), landing row
S=[]
xs=[10,17,24,31,38,58,66,73,80,86,44,52,20,70]
for x in xs:
    cen=36<=x<=60
    S.append(dict(x=x,off=random.randint(0,95),ln=random.choice([6,8,10,12]),land=random.randint(80,88),col=random.choice([M,L]) if not cen else L,sp=11))
def frame(i):
    im=Image.new('RGBA',(96,96),(0,0,0,0));d=ImageDraw.Draw(im)
    # soft ground glow (thin ellipse, dithered), low
    for yy,xx0,xx1,c in ((88,22,74,D),(87,30,66,M)):
        for x in range(xx0,xx1):
            if (x+yy)%2==0:d.point((x,yy),fill=c)
    for s in S:
        head=(s['off']+s['sp']*i)%(96+s['ln']+12)-s['ln']   # y of the head (the lowest pixel), wraps above the top
        if head<s['land']:
            for k in range(s['ln']):
                y=head-k
                if 0<=y<96 and y<s['land']:
                    d.point((s['x'],y),fill=(s['col'] if k<s['ln']//2 else (M if s['col']==L else D)))
        elif head<s['land']+3:
            x,y=s['x'],s['land']   # landing sparkle
            d.point((x,y),fill=L);d.point((x-1,y),fill=M);d.point((x+1,y),fill=M);d.point((x,y-1),fill=M)
        # a tiny twinkle beside some streaks
    for (x,y0,ph) in ((14,30,0),(78,44,3),(48,22,6),(30,60,2),(64,66,5)):
        if (i+ph)%9<3:
            d.point((x,y0),fill=L);d.point((x-1,y0),fill=M);d.point((x+1,y0),fill=M);d.point((x,y0-1),fill=M);d.point((x,y0+1),fill=M)
    return im
st=Image.new('RGBA',(864,96),(0,0,0,0))
for i in range(9):st.paste(frame(i),(i*96,0))
st.save(O+'fx_aura_heal.png')
# preview on the stage colour
bgc=(60,70,80,255);fs=[]
for i in range(9):
    c=Image.new('RGBA',(96*3,96*3),bgc);f=st.crop((i*96,0,i*96+96,96)).resize((288,288),Image.NEAREST);c.alpha_composite(f);fs.append(c.convert('RGB'))
fs[0].save('docs/art/boards/aura-heal-redraw.gif',save_all=True,append_images=fs[1:],duration=110,loop=0)
B=Image.new('RGB',(9*100,100),bgc[:3])
for i in range(9):
    f=st.crop((i*96,0,i*96+96,96));B.paste(f,(i*100,2),f)
B.save('docs/art/boards/aura-heal-redraw.png')
