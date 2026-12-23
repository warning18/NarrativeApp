"""Breath version of the six fighters' idles, by code, 0 gens: on 4 of the 8 frames the head, shoulders, arms and held weapon rise 1 art px together, legs and feet stay, the opened row is filled with the row below (the rule of lib/widgets/foe_breath.dart: split at 45% of the ink rows). python3 art/pixellab-style-test/breath.py"""
import numpy as np,os
from PIL import Image
ks=['lantern_warden','vigil_watcher','mire_courtier','salt_crow','cinder_blade','ashen_penitent'];UP=(2,3,4,5)
os.makedirs('art/proposals/clan-pro/idle_breath',exist_ok=True)
def breath(a,split,bx0,bx1):
    """a: 48x48x4. rows <= split (and what hangs outside the body column span below it: the weapon, the cloth) move up 1."""
    out=np.zeros_like(a);H,W=a.shape[:2]
    low=np.zeros((H,W),bool);low[split+1:,bx0:bx1+1]=True        # legs and feet: stay
    out[low]=a[low]
    up=~low                                                      # everything else rises 1 px together
    ys,xs=np.where(up&(a[...,3]>0))
    for y,x in zip(ys,xs):
        if y-1>=0:out[y-1,x]=a[y,x]
    # the pixel the rise opens: filled with the row below it, inside the body span only
    for x in range(bx0,bx1+1):
        if out[split,x,3]==0 and a[split+1,x,3]>0 and a[split,x,3]>0:
            below=a[split+1,x];above=out[split-1,x]           # above = the row that just rose from this one
            lum=lambda p:int(p[0])+int(p[1])+int(p[2])
            # the row below may be the dark outline of the collar or a belt: then take the cloth colour above, so no black line flashes
            out[split,x]=above if (lum(below)<170 and lum(above)>=170) else below
    return out
for v in ('east','north'):
    for k in ks:
        still=np.array(Image.open(f'art/proposals/clan-pro/{k}_{v}.png').convert('RGBA'))
        rows=np.where((still[...,3]>0).any(1))[0];top,bot=rows.min(),rows.max();split=top+round((bot-top)*0.45)
        # the body column span just under the split: the legs / skirt, so a weapon or a cloak outside it rises with the arms
        zone=still[split+1:split+5,:,3]>0;cols=np.where(zone.any(0))[0]
        # central connected span around the figure's middle
        mid=int(np.median(np.where((still[...,3]>0).any(0))[0]));bx0=bx1=mid
        while bx0-1>=0 and zone[:,bx0-1].any():bx0-=1
        while bx1+1<48 and zone[:,bx1+1].any():bx1+=1
        s=np.array(Image.open(f'art/proposals/clan-pro/idle/{k}_idle_{v}_8f.png').convert('RGBA'));fr=[s[:,i*48:(i+1)*48].copy() for i in range(8)]
        for i in UP:fr[i]=breath(fr[i],split,bx0,bx1)
        o=np.zeros_like(s)
        for i,f in enumerate(fr):o[:,i*48:(i+1)*48]=f
        Image.fromarray(o).save(f'art/proposals/clan-pro/idle_breath/{k}_idle_{v}_8f.png');print(k,v,'split',split,'span',bx0,bx1)
