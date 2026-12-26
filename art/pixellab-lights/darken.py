"""Dark version of a lit tower plate, by code: only the 30 windows change (their warm light becomes cold dark stone values); pixel-identical elsewhere."""
import sys,numpy as np
from PIL import Image
from scipy import ndimage as ndi
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
RAMP=np.array([H('090A14'),H('10141F'),H('151D28'),H('202E37'),H('394A50')])
def darken(src,out):
    a=np.array(Image.open(src).convert('RGB')); ai=a.astype(int)
    warm=(ai[...,0]>150)&(ai[...,0]>ai[...,2]+40)
    lab,n=ndi.label(ndi.binary_dilation(warm,iterations=1)); sizes=ndi.sum(warm,lab,range(1,n+1)); objs=ndi.find_objects(lab)
    b=a.copy(); count=0
    for o,s in zip(objs,sizes):
        cy=(o[0].start+o[0].stop)//2; cx=(o[1].start+o[1].stop)//2
        if s<25 or not (50<=cx<130 and 26<=cy<262): continue
        count+=1
        y0,y1=max(0,o[0].start-1),o[0].stop+1; x0,x1=max(0,o[1].start-1),o[1].stop+1
        for y in range(y0,y1):
            for x in range(x0,x1):
                r,g,bl=ai[y,x]; lum=(0.3*r+0.59*g+0.11*bl)/255
                if r>g+14 or lum>0.38:                       # warm or bright: the light
                    b[y,x]=RAMP[min(4,int(lum*5.5))]
    Image.fromarray(b).save(out); return count
if __name__=='__main__':
    for n in ('tower0_s1_st140','tower1_s2_st200'):
        print(n,darken(f'art/pixellab-lights/raw/{n}.png',f'art/pixellab-lights/{n}_dark.png'))
