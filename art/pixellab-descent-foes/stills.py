"""Assemble the 13 Descent foe stills (PNG8 own palette, transparency) + the board on the Descent plates. python3 art/pixellab-descent-foes/stills.py"""
from PIL import Image,ImageDraw,ImageFont
import numpy as np,os
R='art/pixellab-descent-foes/raw/';BS='art/pixellab-descent-foes/raw_beasts/';P='art/pixellab/descent-plates/' if False else 'art/pixellab-descent/handoff/plates/'
src={'howler_pack':BS+'howler_pack_clean.png','leafcutters':BS+'leafcutters3_0.png','jaguar':BS+'jaguar3_0_flip.png','thorn_liana':R+'thorn_liana3/Idle/rotations/south.png',
'caiman':BS+'caiman2_0.png','strangler_fig':R+'strangler_fig/Idle/rotations/south.png','crow_expedition':R+'crow_expedition/Idle/rotations/south.png',
'relic_hunters':R+'relic_hunters/Idle/rotations/south.png','lantern_husk':R+'lantern_husk/Idle/rotations/south.png',
'moss_warden':R+'moss_warden/Idle/rotations/south.png','stone_sentinel':R+'stone_sentinel/Idle/rotations/south.png','bone_keeper':R+'bone_keeper/Idle/rotations/south.png','waking_finger':BS+'hand6_0.png'}
plate={'howler_pack':'hall','leafcutters':'hall','jaguar':'hall','thorn_liana':'hall','caiman':'rootstair','strangler_fig':'rootstair','crow_expedition':'rootstair','relic_hunters':'nave','lantern_husk':'nave','moss_warden':'hall','stone_sentinel':'hall','bone_keeper':'cistern','waking_finger':'hand'}
ims={}
for k,f in src.items():
    im=Image.open(f).convert('RGBA')
    if k in ('moss_warden','bone_keeper'):im=im.transpose(Image.FLIP_LEFT_RIGHT)  # weapon toward the hero (left)
    a=np.array(im);op=a[...,3]>0
    rgb=a[...,:3][op];cols,inv=np.unique(rgb,axis=0,return_inverse=True);assert len(cols)<255,k
    p=np.zeros(a.shape[:2],np.uint8);p[op]=inv.reshape(-1)+1
    out=Image.new('P',im.size);pl=[0,0,0]+cols.flatten().tolist();out.putpalette(pl+[0]*(768-len(pl)));out.putdata(p.flatten().tolist())
    out.save(f'art/proposals/descent-foes/descent_{k}_south.png',transparency=0);ims[k]=im
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',13)
names=list(src);cols=5;rows=3;cw,ch=360,290
B=Image.new('RGB',(cols*(cw+8)+8,rows*(ch+22)+8),(20,22,26));d=ImageDraw.Draw(B)
for i,k in enumerate(names):
    pl=Image.open(P+f'descent_{plate[k]}.png').convert('RGBA');im=ims[k]
    a=np.array(im)[...,3];ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0]
    crop=im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1));x=122-crop.width//2;y=301-crop.height
    pl.alpha_composite(crop,(x,y));c=pl.crop((0,175,180,320)).convert('RGB').resize((cw,290),Image.NEAREST)
    cx=8+(i%cols)*(cw+8);cy=8+(i//cols)*(ch+22)
    B.paste(c,(cx,cy+18));d.text((cx,cy),f'{k} ({plate[k]})',font=F,fill=(231,213,179))
B.save('docs/art/boards/descent-foes-stills.png')
