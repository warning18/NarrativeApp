"""Skill-icon sample: the existing 16x16 rarity container (glyph pixels erased), the PixelLab glyph reduced by code to <=9x9 in cream + the icon's own accent colour. Output art/handoff/skill-icons-sample/<skill>.png (16x16) + board."""
import os,sys,numpy as np
from collections import Counter
from PIL import Image,ImageDraw
O='art/handoff/skill-icons-sample/';os.makedirs(O,exist_ok=True)
K=['power_strike','rogue_backstab','fireball','cleric_smite','ranger_aimed_shot','dwarf_hammer_blow']
CONT={'rogue_backstab':'rogue_poison_blade'}
CREAM=(0xFF,0xF6,0xE0,255);OUT=(9,10,20,255)
def load(k):
    p=f'art/pixellab-skillicons/raw/{k}_{len([f for f in os.listdir("art/pixellab-skillicons/raw") if f.startswith(k+"_")])-1}.png';return Image.open(p).convert('RGBA')
def build(k,size=9,thr=0.62):
    old=np.array(Image.open(f'assets/icons/skills/{CONT.get(k,k)}.png').convert('RGBA'))
    cnt=Counter(map(tuple,old.reshape(-1,4).tolist()));cnt.pop((9,10,20,0),None)
    non=[c for c,_ in cnt.most_common() if c[:3]!=(9,10,20) and c[:3]!=(255,246,224)]
    body=non[0];accent=non[1] if len(non)>1 else CREAM
    # erase old glyph: pixels not outline (090A14 opaque) and not body -> body, inside diamond only
    a=old.copy()
    for y in range(16):
        for x in range(16):
            px=tuple(a[y,x])
            if px[3]==255 and px[:3]!=(9,10,20) and px!=body:a[y,x]=body
    g=load(k);g=g.crop(g.getbbox());s=min(size/g.width,size/g.height);w,h=max(1,round(g.width*s)),max(1,round(g.height*s))
    g=g.resize((w,h),Image.BOX);ga=np.array(g).astype(float);al=ga[...,3]/255
    lum=(ga[...,0]*.3+ga[...,1]*.59+ga[...,2]*.11)/255
    x0,y0=(16-w)//2,(16-h)//2
    for y in range(h):
        for x in range(w):
            if al[y,x]>=0.4:a[y0+y,x0+x]=CREAM if lum[y,x]>=thr else accent
    return Image.fromarray(a)
if __name__=='__main__':
    ks=[k for k in K if os.path.exists(f'art/pixellab-skillicons/raw/{k}_0.png')]
    B=Image.new('RGB',(len(ks)*150,2*150+20),(40,44,52));d=ImageDraw.Draw(B)
    for i,k in enumerate(ks):
        im=build(k);im.save(O+k+'.png')
        for r,(p,lab) in enumerate([(f'assets/icons/skills/{CONT.get(k,k)}.png','today'),(O+k+'.png','sample')]):
            ii=Image.open(p).convert('RGBA').resize((128,128),Image.NEAREST);B.paste(ii,(i*150+10,r*150+22),ii);d.text((i*150+10,r*150+6),f'{k} {lab}',fill='white')
    B.save('docs/art/boards/skill-icons-sample.png')
