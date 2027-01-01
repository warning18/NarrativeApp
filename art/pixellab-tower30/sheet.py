"""Page mock: plate 2.33 dp/px, hero 1.67, foes 1.33, 3 px per dp, page 384x832 dp."""
import sys;sys.path.insert(0,'tool')
from PIL import Image,ImageDraw
import numpy as np
from apollo_remap import remap
P=3;DP=(384,832)
PL=2.33;HE=1.67;FO=1.33
def fit(im,scale):
    s=max(1,round(scale*P));return im.resize((im.width*s,im.height*s),Image.NEAREST),s
def page(plate,foe_files,label,finish=True):
    pl=Image.open(plate).convert('RGBA')
    if finish: pl=remap(pl)
    W,H=DP[0]*P,DP[1]*P
    pg=Image.new('RGBA',(W,H),(24,22,32,255))
    big=pl.resize((round(180*PL*P),round(320*PL*P)),Image.NEAREST)   # 7 px per plate pixel
    ox=-(big.width-W)//2
    pg.alpha_composite(big,(ox,0))
    def place(img,scale,feet_plate_y,cx_plate):
        im=Image.open(img).convert('RGBA');bb=im.getbbox();im=im.crop(bb)
        s=max(1,round(scale*P));im=im.resize((im.width*s,im.height*s),Image.NEAREST)
        cx=ox+cx_plate*PL*P;fy=feet_plate_y*PL*P
        pg.alpha_composite(im,(int(cx-im.width/2),int(fy-im.height)))
    for f,x in zip(foe_files,(75,110)): place(f,FO,162,x)
    place('art/handoff/warriors-stills/goblin8/native64/goblin_olive_64_north.png',HE,230,32)
    d=ImageDraw.Draw(pg);d.rectangle((0,0,W,18),fill=(0,0,0,200));d.text((6,3),label,fill=(255,255,255))
    return pg.convert('RGB')
FOES=['art/handoff/foes-front/white_soldier_south.png','art/handoff/foes-front/wreck_scavenger_south.png']
items=[('art/handoff/fight-view-generated/T1_floors1-9.png','today gen_t1',False),('art/handoff/fight-view-generated/T3_floors16-19.png','today gen_t3',False),
('art/pixellab-tower30/raw/pro_z1.png','pro zone 1 Roots (180x320)',True),('art/pixellab-tower30/raw/pixen_z1_s3.png','pixen zone 1 Roots (180x320)',True),('art/pixellab-tower30/raw/pro_z4.png','pro zone 4 Great Shaft (180x320)',True)]
pgs=[page(p,FOES,l,f) for p,l,f in items]
for (p,l,f),g in zip(items,pgs): g.save('art/pixellab-tower30/page_'+p.split('/')[-1])
sm=[g.resize((g.width//2,g.height//2),Image.BOX) for g in pgs]
S=Image.new('RGB',(sum(g.width for g in sm)+10*len(sm),sm[0].height),(24,22,32));x=0
for g in sm: S.paste(g,(x,0));x+=g.width+10
S.save('art/pixellab-tower30/sheet_backgrounds.png');print(S.size)
