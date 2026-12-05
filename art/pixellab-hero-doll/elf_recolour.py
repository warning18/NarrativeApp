"""Option A mock: recolour the five elves by palette swap (no generation): a hair ramp and a cloth hue per calling.
python3 art/pixellab-hero-doll/elf_recolour.py"""
import colorsys,numpy as np,os
from PIL import Image,ImageDraw
SKIN=[(246,216,194),(235,187,159),(229,175,143),(201,147,111),(224,138,120),(210,162,128)]
HAIR_SRC={(35,37,42),(59,64,67),(84,68,67),(111,90,76),(143,118,101),(48,48,53),(48,52,56)}
RAMP={ # dark -> light
'warrior':[(70,28,20),(110,44,26),(150,70,36),(185,100,50)],         # auburn
'mage':[(110,118,130),(150,158,170),(190,198,208),(225,230,238)],      # silver
'rogue':[(10,14,24),(24,34,52),(40,56,80),(66,88,120)],               # raven with blue
'cleric':[(150,140,120),(190,180,160),(225,215,195),(250,244,230)],   # white-gold
'ranger':[(120,90,40),(160,125,55),(200,165,75),(235,205,110)]}       # blond
HUE={'warrior':(0.06,0.38),'mage':(0.68,0.40),'rogue':(0.33,0.40),'cleric':(0.58,0.18),'ranger':(0.50,0.38)} # hue, min saturation
LUMS=sorted(HAIR_SRC,key=lambda c:sum(c))
def near(c,pal,t=40):return any(sum((a-b)**2 for a,b in zip(c,p))<t*t for p in pal)
def recolour(im,k,head_h=20):
    a=np.array(im.convert('RGBA'));out=a.copy();ramp=RAMP[k];hue,smin=HUE[k]
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            if a[y,x,3]==0:continue
            c=tuple(int(v) for v in a[y,x,:3])
            if c[0]<12 and c[1]<12 and c[2]<12:continue          # the outline
            if near(c,SKIN,18):continue
            if y<head_h and c in HAIR_SRC:
                i=min(3,max(0,LUMS.index(c)*4//len(LUMS)));out[y,x,:3]=ramp[i];continue
            if y<head_h:continue                                  # the face, eyes and the rest of the head stay
            h,s,v=colorsys.rgb_to_hsv(*[q/255 for q in c])
            if v<0.12 or (v>0.93 and s<0.1):continue
            s2=max(s,smin) if s<0.5 else s
            r,g,b=colorsys.hsv_to_rgb(hue,s2,v);out[y,x,:3]=[round(r*255),round(g*255),round(b*255)]
    return Image.fromarray(out)
if __name__=='__main__':
    src={'warrior':'turntable_weapons','mage':'turntable_weapons','rogue':'turntable_weapons','cleric':'turntable','ranger':'turntable'}
    ks=['warrior','mage','rogue','cleric','ranger'];dirs=['south','east','north']
    B=Image.new('RGB',(len(ks)*2*(3*100)//2+20,3*108+40),(60,62,76));d=ImageDraw.Draw(B)
    W=len(dirs)*52
    for ci,k in enumerate(ks):
        x0=ci*(2*W+16)+6
        d.text((x0,4),f'elf {k}: today | recoloured',fill='white')
        for di,dr in enumerate(dirs):
            im=Image.open(f'art/pixellab-hero-doll/{src[k]}/elf_{k}/{dr}.png').convert('RGBA')
            rc=recolour(im,k);os.makedirs('art/pixellab-hero-doll/elf_recolour_mock/'+k,exist_ok=True)
            for j,(t,imm) in enumerate((('a',im),('b',rc))):
                big=imm.resize((96,96),Image.NEAREST) if False else imm
                B.paste(imm.resize((72,72),Image.NEAREST),(x0+j*W+di*0+di*52 if False else x0+j*(W)+di*0,0),None) if False else None
            for j,imm in enumerate((im,rc)):
                B.paste(imm.resize((48,48),Image.NEAREST),(x0+j*(W+8)+di*52,20+0),imm.resize((48,48),Image.NEAREST))
            rc.save(f'art/pixellab-hero-doll/elf_recolour_mock/{k}/{dr}.png')
    B.save('/tmp/sn3/elf_mock_raw.png');print(B.size)
