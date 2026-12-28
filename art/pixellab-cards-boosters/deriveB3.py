"""B clan packs v3: one plain fold above the emblem (built on the gear pack's simple shape, not the double-arched crows body), each clan its own cloth tone, a light stamped clan emblem. Code."""
import sys
sys.path.insert(0,'art/pixellab-cards-boosters'); sys.path.insert(0,'art/pixellab-packets')
import numpy as np
from PIL import Image
import deriveB2 as B2
H=B2.H
TONES={
 'crows':['10141F','1E1D39','402751','394A50','577277','7A367B','819796'],
 'mire':['10141F','19332D','25562E','25562E','468232','75A743','A8CA58'],
 'dominion':['10141F','172038','253A5E','3C5E8B','4F8FBA','73BED3','A4DDDB'],
 'vigil':['10141F','151D28','202E37','394A50','577277','819796','A8B5B2'],
 'compact':['341C27','602C2C','884B2B','BE772B','DE9E41','E8C170','E7D5B3'],
 'penitents':['241527','411D31','752438','A53030','CF573C','DA863E','E8C170'],
}
for k,v in TONES.items():
    B2.TARGET[k]=[H(c) for c in v]; B2.DISC[k]=H(TONES[k][1]); B2.STAMP[k]=H('E7D5B3'); B2.CORD[k]=H('A8B5B2'); B2.SRC[k]=B2.SRC['gear']
def closed(kind):
    a=B2.to46(np.array(Image.open(B2.SRC['gear']).convert('RGBA'))[4:92])
    anvil=(a[...,:3]==np.array(H('151D28'))).all(-1)&(a[...,3]>0); a[anvil,:3]=H('602C2C')
    slab=a[28:28+14].copy(); a=np.concatenate([a[:28],slab,a[28:]],axis=0)          # 88 -> 102: a longer plain stretch under the crimp
    a=B2.recolour(a,kind)
    # one plain fold: a single soft darker curve across the plain stretch above the disc
    h=a.shape[0]
    fold=H(TONES[kind][1])
    for x in range(4,42):
        y=30+int(2.2*np.sin((x-4)/38*np.pi))
        if a[y,x,3]: a[y,x,:3]=fold
        if a[y+1,x,3] and (x%2==0): a[y+1,x,:3]=H(TONES[kind][2])
    return B2.disc_and_stamp(a,kind,tall=14)
if __name__=='__main__':
    import os; os.makedirs('art/pixellab-cards-boosters/packets/B3',exist_ok=True)
    W=Image.new('RGBA',(18*104,360),(52,60,76,255)); x=6
    for kind in TONES:
        c=closed(kind)
        for st,a in (('closed',c),('cracked',B2.cracked(c)),('open',B2.open_(kind,c,14))):
            im=Image.fromarray(a); im.save(f'art/pixellab-cards-boosters/packets/B3/packet_B_clan_{kind}_{st}.png')
            if st=='closed': W.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x,4)); x+=104
    W.crop((0,0,x,360)).convert('RGB').save('/tmp/clans.png')
