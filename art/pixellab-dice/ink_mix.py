"""Mix: stone textures pulled toward the ink tones by code (darker, less saturated, Apollo snap), with the cream double-line ink frame on all four (0 gens). python3 art/pixellab-dice/ink_mix.py"""
import colorsys,numpy as np,os
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in '172038 253A5E 3C5E8B 4F8FBA 73BED3 A4DDDB 19332D 25562E 468232 75A743 A8CA58 D0DA91 4D2B32 7A4841 AD7757 C09473 D7B594 E7D5B3 341C27 602C2C 884B2B BE772B DE9E41 E8C170 241527 411D31 752438 A53030 CF573C DA863E 1E1D39 402751 7A367B A23E8C C65197 DF84A5 090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9 F2C14E FFF6E0'.split()]
TUNE={'frost':(0.8,0.36),'flame':(0.5,0.62),'void':(0.5,0.66),'liora':(0.5,0.62)}
INSET={'flame':4,'frost':7,'void':11,'liora':5}
SRC={'flame':'flame_die_face48','frost':'frost_die_face48','void':'void_die_face48','liora':'liora_die_face48'}
def tone(c,sat=0.62,val=0.7):
    h,s,v=colorsys.rgb_to_hsv(*[x/255 for x in c]);r=colorsys.hsv_to_rgb(h,s*sat,v*val);return tuple(round(x*255) for x in r)
def snap(c):
    p=np.array(PAL,float);return PAL[int(((p-np.array(c))**2*np.array([2,4,3])).sum(1).argmin())]
def make(k):
    im=Image.open(f'art/pixellab-dice/handoff/{SRC[k]}.png').convert('RGB');n=INSET[k]
    inner=im.crop((n,n,48-n,48-n)).resize((40,40),Image.NEAREST)
    out=Image.new('RGB',(48,48))
    out.paste(inner,(4,4))
    px=out.load()
    for y in range(48):
        for x in range(48):
            e=min(x,y,47-x,47-y)
            if e<2:px[x,y]=H('EBEDE9')
            elif e==2:px[x,y]=H('151D28')
            elif e==3:px[x,y]=H('A8B5B2')
            else:px[x,y]=snap(tone(px[x,y],*TUNE.get(k,(0.5,0.62))))
    return out
if __name__=='__main__':
    os.makedirs('art/pixellab-dice/handoff_mix',exist_ok=True)
    for k in SRC:make(k).save(f'art/pixellab-dice/handoff_mix/{k}_die_face48_mix.png')
