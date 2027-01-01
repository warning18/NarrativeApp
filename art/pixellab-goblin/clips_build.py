import sys,os,numpy as np
from PIL import Image
from scipy import ndimage as ndi
D='art/handoff/goblin-weapons/clips/';os.makedirs(D,exist_ok=True)
plate=Image.open('art/handoff/brutalist/floor_galleries_vast.png').convert('RGBA')
floor=plate.crop((100,350,260,478))      # 160x128 of the Galleries floor
def place(n):
    a=Image.open(f'art/handoff/goblin-weapons/stills4/{n}_cut_64.png').convert('RGBA');bb=a.getbbox();c=a.crop(bb)
    cv=Image.new('RGBA',(128,128),(0,0,0,0));cv.alpha_composite(c,(64-c.width//2,116-c.height));return cv
def load(n,s): return [Image.open(f'art/pixellab-goblin/raw/clips/{n}_{s}/f{i}.png').convert('RGBA') for i in range(9)]
def effect_bomb(fr,weapon):
    a=np.array(fr);r,g,b,al=[a[...,i].astype(int) for i in range(4)]
    m=(al>0)&(g>r+10)&(g>b+10)
    o=np.zeros_like(a);o[m]=a[m];return Image.fromarray(o)
def effect_machine(fr,weapon):
    a=np.array(fr);w=np.array(weapon)[...,3]>0
    wd=ndi.binary_dilation(w,iterations=1)
    m=(a[...,3]>0)&~wd
    # drop the clip's own chimney stub: pixels close above the approved chimney that are dark
    o=np.zeros_like(a);o[m]=a[m]
    dark=(o[...,:3].sum(2)<300)&(o[...,3]>0)
    o[dark]=0
    return Image.fromarray(o)
def build(n,s,eff,impact,durs,name):
    weapon=place(n);frames=load(n,s);out=[]
    for i,fr in enumerate(frames):
        c=Image.new('RGBA',(160,128),(0,0,0,0));c.alpha_composite(weapon,(16,0))
        e=eff(fr,weapon);c.alpha_composite(e,(16,0));out.append(c)
    bg=[];gif=[]
    for c in out:
        f=floor.copy();f.alpha_composite(c);gif.append(f.resize((320,256),Image.NEAREST).convert('P',palette=Image.ADAPTIVE))
    gif[0].save(D+name+'.gif',save_all=True,append_images=gif[1:],duration=durs,loop=0,disposal=2)
    for i,c in enumerate(out): c.save(D+f'{name}_f{i}.png')
    cols=5;rows=(len(out)+cols-1)//cols;sh=Image.new('RGBA',(cols*324,rows*260),(46,54,68,255))
    for k,c in enumerate(out):
        f=floor.copy();f.alpha_composite(c);sh.alpha_composite(f.resize((320,256),Image.NEAREST),((k%cols)*324,(k//cols)*260))
    sh.save(D+name+'_sheet.png');out[impact].save(D+name+'_impact.png')
build('bomb',51,effect_bomb,5,[150,80,80,80,80,250,90,90,120],'stink_bomb_cloud')
build('machine',52,effect_machine,4,[150,80,80,80,250,90,90,90,120],'healing_machine_steam')
