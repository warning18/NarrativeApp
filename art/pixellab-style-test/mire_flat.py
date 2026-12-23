"""Mire courtier: flatten the camouflage coat and cloak to plain green (two tones + the shade) in all 8 directions, by code, 0 gens. Keeps the beret (rows above the chin), the collar, the belt, the sword, the skin and the outline."""
import numpy as np,colorsys
from PIL import Image
from scipy import ndimage as ndi
D8=['west','south','east','north','south-east','north-east','north-west','south-west']
SHADE,BASE,LIGHT=np.array([0x2B,0x48,0x2E],np.uint8),np.array([0x3E,0x6A,0x3A],np.uint8),np.array([0x5C,0x8C,0x4A],np.uint8)
def hsv(a):
    r,g,b=[a[...,i]/255. for i in range(3)];mx=np.maximum(np.maximum(r,g),b);mn=np.minimum(np.minimum(r,g),b);d=mx-mn+1e-9
    h=np.where(mx==r,((g-b)/d)%6,np.where(mx==g,(b-r)/d+2,(r-g)/d+4))*60;s=np.where(mx>0,d/(mx+1e-9),0);return h,s,mx
def flat(path):
    im=np.array(Image.open(path).convert('RGBA'));op=im[...,3]>0;h,s,v=hsv(im[...,:3].astype(float))
    ys=np.where(op.any(1))[0];top=ys.min();chin=top+int(0.42*(ys.max()-top+1))
    body=op&(np.arange(48)[:,None]>=chin)
    green=(h>=55)&(h<=165)&(s>0.12)&(v>0.12)&(v<0.8)
    bluegrey=(h>=185)&(h<=265)&(s>0.12)&(v>0.10)&(v<0.38)
    cand=body&(green|bluegrey)
    # smooth the brightness inside the coat so the pattern goes, then 3 tones
    vv=np.where(cand,v,np.nan);vs=ndi.generic_filter(np.nan_to_num(vv,nan=-1),lambda w:np.median(w[w>=0]) if (w>=0).any() else -1,size=5)
    t=np.where(cand,np.where(vs<0,v,vs),0)
    out=im.copy();tone=np.where(t<0.27,0,np.where(t<0.42,1,2))
    for i,c in enumerate([SHADE,BASE,LIGHT]):out[...,:3][cand&(tone==i)]=c
    return Image.fromarray(out)
if __name__=='__main__':
    import os;os.makedirs('art/proposals/clan-pro/flat',exist_ok=True)
    B=Image.new('RGBA',(8*200,400),(45,55,50,255))
    for i,dn in enumerate(D8):
        src=f'art/pixellab-style-test/raw/mire_courtier_pro/Idle/rotations/{dn}.png';f=flat(src);f.save(f'art/proposals/clan-pro/flat/mire_courtier_{dn}.png')
        o=Image.open(src).convert('RGBA');B.alpha_composite(o.resize((192,192),Image.NEAREST),(i*200,0));B.alpha_composite(f.resize((192,192),Image.NEAREST),(i*200,200))
    B.save('/tmp/mire_flat.png')
