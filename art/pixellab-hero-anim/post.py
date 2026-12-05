"""Build the hero idle and walk strips: download each figure's zip, crop the skeleton-v3 walk (80x80) to 48x48 with the feet on the last row, snap to the hero palette, mirror east to west.
python3 art/pixellab-hero-anim/post.py"""
import json,os,glob,subprocess
import numpy as np
from PIL import Image,ImageDraw
pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGB');PAL=np.array(sorted(set(pal.getdata())))
def snap(im):
    a=np.array(im.convert('RGBA'));rgb=a[...,:3].reshape(-1,3).astype(int)
    idx=((rgb[:,None,:]-PAL[None,:,:].astype(int))**2).sum(2).argmin(1)
    return Image.fromarray(np.dstack([PAL[idx].reshape(a.shape[:2]+(3,)).astype('uint8'),np.where(a[...,3]>=128,255,0).astype('uint8')]),'RGBA')
jobs=json.load(open('art/pixellab-hero-anim/jobs_batch.json'))
FIG={k:v['idle'][0] for k,v in jobs.items()}
FIG['elf_warrior']='881442c2-c301-4b3f-8bf9-3df7163a9886'
FIG['human_warrior']='706d0ba1-b659-48df-b47e-caede4b5fec4'
STATE={'human_mage':'Hero_Mage','human_rogue':'Hero_Rogue_Basic','human_cleric':'cleric','human_ranger':'rogue_starter','human_warrior':'Hero_basic_warrior'}
os.makedirs('art/pixellab-hero-anim/raw/zips',exist_ok=True)
def get(k):
    d=f'art/pixellab-hero-anim/raw/zips/{k}'
    if not os.path.exists(d+'/done'):
        os.makedirs(d,exist_ok=True)
        subprocess.run(f'cd {d} && curl -sS -m 180 -o c.zip "https://api.pixellab.ai/mcp/characters/{FIG[k]}/download" && unzip -qo c.zip && rm -f c.zip && touch done',shell=True)
    return d
def frames(d):return [Image.open(f) for f in sorted(glob.glob(d+'/frame_*.png'))]
def strip(fs):
    s=Image.new('RGBA',(48*len(fs),48),(0,0,0,0))
    for i,f in enumerate(fs):s.paste(f,(i*48,0))
    return s
F='art/pixellab-hero-anim/final/';os.makedirs(F,exist_ok=True)
rep={}
for k in sorted(FIG):
    d=get(k)
    base=d+('/'+STATE[k] if k in STATE else '/Idle')+'/animations/'
    idle=frames(base+'idle_east/east')
    if not idle:print('NO IDLE',k);continue
    idle=[snap(f.crop((0,0,48,48)) if f.size==(48,48) else f) for f in idle]
    strip(idle).save(f'{F}{k}_idle_east.png')
    walk=[]
    if not k.startswith('human_'):
        raw=[snap(f) for f in frames(base+'walk_skel/east')]
        if not raw:print('NO WALK',k)
        else:
            bb=[f.getbbox() for f in raw];x0=min(b[0] for b in bb);x1=max(b[2] for b in bb);y1=max(b[3] for b in bb)
            cx=(x0+x1)//2;left=cx-24;top=y1-47
            walk=[f.crop((left,top,left+48,top+48)) for f in raw]
            strip(walk).save(f'{F}{k}_walk_east.png');strip([f.transpose(Image.FLIP_LEFT_RIGHT) for f in walk]).save(f'{F}{k}_walk_west.png')
    rep[k]=(len(idle),len(walk))
print(rep)
json.dump(rep,open('art/pixellab-hero-anim/frames_report.json','w'))
