"""Material frames (4 px) drawn by code per die family, in the die's own ramp: lines and strips, no studs. 0 gens. python3 art/pixellab-dice/frames.py"""
import random,os,sys
from PIL import Image
sys.path.insert(0,'art/pixellab-dice')
from fam_mix import D,H
INK=H('090A14')
EXTRA={'flame_die':('stone','1e0f12','4a2a28','8a4a38'),'frost_die':('glass','151d28','394a50','819796'),'void_die':('glass','1e1d39','402751','7a367b'),'liora_die':('wood','14261a','2c4a2c','5a7a46')}
def frame(fam,dk,md,lt,seed):
    r=random.Random(seed);dk,md,lt=H(dk),H(md),H(lt);P={}
    for y in range(48):
        for x in range(48):
            e=min(x,y,47-x,47-y)
            if e>3:continue
            top=y==e and x>=e and x<=47-e;left=x==e and y>=e and y<=47-e;bot=y==47-e and x>=e;right=x==47-e and y>=e
            along=x if (y<4 or y>43) else y        # position along the edge
            c=md
            if e==0:c=INK
            elif fam=='iron':          # riveted edge strips: lines with gaps, no studs
                c=[None,lt if along%8 else dk,md,dk][e]
            elif fam=='wood':          # grain rim
                c=[None,md if r.random()>.25 else dk,lt if r.random()>.5 else md,dk][e]
            elif fam=='bone':          # worn bone rim with chips
                c=[None,lt,lt if r.random()>.2 else md,md][e]
                if r.random()<.1:c=dk
            elif fam=='glass':         # bevelled edge: light top/left, dark bottom/right
                lit=(y<24 and y<=x and y<47-x) or (x<24 and x<y and x<47-y)
                c=[None,lt if lit else dk,lt if lit else md,md][e]
            elif fam=='bronze':        # engraved: a meander of dashes
                c=[None,md,lt if (along//2)%2 else dk,dk][e]
            elif fam=='wax':           # smooth wax rim, thicker at the top
                c=[None,lt,md,dk][e]
            elif fam=='lacquer':       # thin lacquered rim, one sheen line
                c=[None,lt if along%12<8 else md,dk,md][e]
            elif fam=='fur':           # fur: short strokes
                c=[None,lt if r.random()>.5 else md,md if r.random()>.4 else dk,dk][e]
            elif fam=='silver':
                c=[None,lt,md,dk][e]
            elif fam=='mud':           # mud with reed ticks
                c=[None,md if r.random()>.3 else dk,dk if r.random()>.3 else md,lt if along%7==0 else md][e]
            elif fam=='stone':         # cut-stone blocks with joints
                j=along%10==0
                c=[None,dk if j else lt,dk if j else md,dk][e]
            elif fam=='bamboo':        # stem with joints
                j=along%12==0
                c=[None,lt,dk if j else md,dk][e]
            P[(x,y)]=c
    # wax drips: thin lines hanging from the top rim, 2 px into the plate
    if fam=='wax':
        for x in r.sample(range(8,40),4):
            for k in (4,5):P[(x,k)]=md
    return P
def build(k,fam,dk,md,lt,seed):
    im=Image.open(f'art/pixellab-dice/handoff_mix/{k}_face48_mix.png').convert('RGB')
    out=im.copy();px=out.load()
    for (x,y),c in frame(fam,dk,md,lt,seed).items():px[x,y]=c
    return out
if __name__=='__main__':
    os.makedirs('art/pixellab-dice/handoff_mix_framed',exist_ok=True)
    for i,(k,v) in enumerate(list(D.items())):
        build(k,v[0],v[1],v[2],v[3],i).save(f'art/pixellab-dice/handoff_mix_framed/{k}_face48_mix_framed.png')
    for i,(k,v) in enumerate(EXTRA.items()):
        build(k,*v,100+i).save(f'art/pixellab-dice/handoff_mix_framed/{k}_face48_mix_framed.png')
