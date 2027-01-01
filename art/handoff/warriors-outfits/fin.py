from PIL import Image
import numpy as np, os
W='art/handoff/warriors-outfits/'
STILL={'goblin':'art/handoff/warriors-stills/goblin8/native64/goblin_olive_64_south.png',
'naga':'art/handoff/warriors-8views/naga_mix4_final/naga_south.png',
'troll':'art/handoff/warriors-8views/troll_blue_horns_final2/troll_south.png'}
CUT={'goblin':25,'naga':24,'troll':27}
def ld(p): return np.array(Image.open(p).convert('RGBA')).astype(int)
for c in STILL:
    o=ld(STILL[c]); pal=np.array(sorted(set(map(tuple,o[o[...,3]>0][:,:3]))))
    for k in ['drawer','inker','kindler','tracker']:
        if (c,k)==('troll','inker'): continue
        p=W+f'{c}_{k}_raw.png'
        if not os.path.exists(p): continue
        f=ld(p)
        # snap colours near the still's own palette (drift)
        for y in range(64):
            for x in range(64):
                if f[y,x,3]==0: continue
                d=np.abs(pal-f[y,x,:3]).sum(1);i=d.argmin()
                if 0<d[i]<=30: f[y,x,:3]=pal[i]
        cut=CUT[c]
        if (c,k)==('goblin','inker'):
            m=np.zeros((64,64),bool);m[7:cut]=o[7:cut,:,3]>0
            f[m]=o[m]
        else:
            f[:cut]=o[:cut]
        Image.fromarray(f.astype('uint8')).save(W+f'{c}_{k}.png')
        D=np.abs(o[:cut,:,:3]-f[:cut,:,:3]).sum(-1)*(o[:cut,:,3]>0)
        print(c,k,'rows',np.where(f[...,3]>0)[0].min(),np.where(f[...,3]>0)[0].max(),'(still',np.where(o[...,3]>0)[0].min(),np.where(o[...,3]>0)[0].max(),') head px changed',int((D>0).sum()))
