"""Descent staging: Apollo snap (hard alpha) of icons, code sprites for the spore and the descent stair node, handoff folders, board. python3 art/pixellab-descent/post.py"""
import json,os,shutil,numpy as np
from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=np.array([H(c) for c in '172038 253A5E 3C5E8B 4F8FBA 73BED3 A4DDDB 19332D 25562E 468232 75A743 A8CA58 D0DA91 4D2B32 7A4841 AD7757 C09473 D7B594 E7D5B3 341C27 602C2C 884B2B BE772B DE9E41 E8C170 241527 411D31 752438 A53030 CF573C DA863E 1E1D39 402751 7A367B A23E8C C65197 DF84A5 090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9 F2C14E FFF6E0'.split()],float)
def snap(im):
    a=np.array(im.convert('RGBA'));d=((a[...,None,:3].astype(float)-PAL[None,None])**2*np.array([2,4,3])).sum(3)
    o=a.copy();o[...,:3]=PAL[d.argmin(2)];o[...,3]=np.where(a[...,3]>=128,255,0);return Image.fromarray(o)
J=json.load(open('art/pixellab-descent/jobs2.json'));J1=json.load(open('art/pixellab-descent/jobs.json'))
PICK={'node_hazard':0,'node_boss':0,'node_fork':0,'foe_howler':0,'foe_jaguar':1,'foe_strangler_fig':0,'foe_moss_warden':0,'foe_stone_sentinel':0,'foe_waking_finger':1,'foe_gardener':0,'wea_drip':1}
def code_spore():
    im=Image.new('RGBA',(16,16),(0,0,0,0));p=im.load()
    for (x,y,c) in ((4,5,'A8CA58'),(5,5,'D0DA91'),(10,3,'75A743'),(11,3,'A8CA58'),(8,10,'D0DA91'),(9,10,'FFF6E0'),(8,11,'A8CA58'),(3,12,'75A743'),(12,9,'75A743')):p[x,y]=H(c)+(255,)
    return im
def code_descent():
    im=Image.new('RGBA',(16,16),(0,0,0,0));d=ImageDraw.Draw(im)
    for i in range(4):d.rectangle([1+i*3,3+i*2,15,5+i*2],fill=H('577277' if i%2 else '819796')+(255,),outline=H('090A14')+(255,))
    d.polygon([(11,7),(15,7),(13,12)],fill=H('DE9E41')+(255,),outline=H('090A14')+(255,))
    return im
os.makedirs('art/pixellab-descent/handoff/plates',exist_ok=True);os.makedirs('art/pixellab-descent/handoff/foes',exist_ok=True);os.makedirs('art/pixellab-descent/handoff/nodes',exist_ok=True);os.makedirs('art/pixellab-descent/handoff/weather',exist_ok=True)
for k in J1:shutil.copy(f'art/pixellab-descent/raw/{k}_{len(J1[k])-1}/get_image_0.png',f'art/pixellab-descent/handoff/plates/descent_{k}.png')
for k,n in PICK.items():
    im=snap(Image.open(f'art/pixellab-descent/raw/{k}_{n}/get_image_0.png'))
    sub={'node':'nodes','foe':'foes','wea':'weather'}[k.split('_')[0]];name=k.split('_',1)[1]
    im.save(f'art/pixellab-descent/handoff/{sub}/{"node_" if sub=="nodes" else ""}{name}{"_16" if im.width==16 else ""}.png')
code_descent().save('art/pixellab-descent/handoff/nodes/node_descent_16.png');code_spore().save('art/pixellab-descent/handoff/weather/spore_16.png')
# board
H_=lambda p:Image.open(p).convert('RGBA')
B=Image.new('RGB',(1130,640),(40,42,54));d=ImageDraw.Draw(B);d.text((4,2),'plates 180x320 (shown 0.8x)',fill='white')
for i,k in enumerate(J1):B.paste(H_(f'art/pixellab-descent/handoff/plates/descent_{k}.png').convert('RGB').resize((144,256),Image.NEAREST),(i*186+3,16));d.text((i*186+3,274),k,fill='white')
x=4;y=300;d.text((4,y-14),'foes 32 px at 3x, node icons and weather 16 px at 6x',fill='white')
for sub in('foes','nodes','weather'):
    for f in sorted(os.listdir(f'art/pixellab-descent/handoff/{sub}')):
        im=H_(f'art/pixellab-descent/handoff/{sub}/{f}');s=im.resize((im.width*(3 if im.width==32 else 6),)*2,Image.NEAREST);B.paste(s,(x,y if im.width==32 else y+110),s);d.text((x,y+(98 if im.width==32 else 210)),f.replace('.png','').replace('_16','')[:13],fill='white');x+=s.width+10
    if x>1000:x=4;y+=0
B.save('docs/art/boards/descent-set-1.png');print(B.size)
