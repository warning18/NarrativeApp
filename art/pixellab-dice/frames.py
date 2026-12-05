"""Material frames (5 px) drawn by code per die family, in the die's own ramp, stronger contrast: lines and strips, no studs. The darkened centre (handoff_mix, 38x38 crop at 5..42) is kept as is. 0 gens. python3 art/pixellab-dice/frames.py"""
import random,os,sys
from PIL import Image
sys.path.insert(0,'art/pixellab-dice')
from fam_mix import D,H
INK=H('090A14');W=5
EXTRA={'flame_die':('stone','1e0f12','4a2a28','8a4a38',None),'frost_die':('glass','151d28','394a50','819796',None),'void_die':('glass','1e1d39','402751','7a367b',None),'liora_die':('wood','14261a','2c4a2c','5a7a46',None)}
def mix(c,t,w=(255,255,255)):return tuple(int(c[i]+(w[i]-c[i])*t) for i in range(3))
def runs(r,n,cols,lo=4,hi=11):
    out=[];c=r.choice(cols)
    while len(out)<n:
        out+= [c]*r.randint(lo,hi);c=r.choice([x for x in cols if x!=c])
    return out
def frame(fam,dk,md,lt,acc,seed):
    r=random.Random(seed);dk,md,lt=H(dk),H(md),H(lt)
    dk=mix(dk,0.35,(0,0,0));lt=mix(lt,0.28);md=mix(md,0.1);acc=H(acc) if acc else None
    ring={e:runs(r,200,[dk,md,lt]) for e in range(1,4)}
    P={}
    for y in range(48):
        for x in range(48):
            e=min(x,y,47-x,47-y)
            if e>=W:continue
            along=x if (y<W or y>47-W) else y
            if e==0:P[(x,y)]=INK;continue
            if e==4:P[(x,y)]=acc or dk;continue
            lit=(y<24 and y<=x and y<47-x) or (x<24 and x<y and x<47-y)
            if fam=='iron':c={1:lt,2:dk if along%6<2 else md,3:lt if along%6 else dk}[e]
            elif fam=='wood':c=ring[e][along]
            elif fam=='bone':c={1:lt,2:lt if r.random()>.22 else dk,3:md if r.random()>.15 else dk}[e]
            elif fam=='glass':c={1:lt if lit else dk,2:lt if lit else md,3:md if lit else dk}[e]
            elif fam=='bronze':c={1:lt,2:dk if (along//2)%2 else lt,3:md}[e]
            elif fam=='wax':c={1:lt,2:md,3:dk}[e]
            elif fam=='lacquer':c={1:md,2:lt,3:dk}[e]
            elif fam=='fur':c=r.choice([dk,md,dk,md,lt]) if e<3 else dk
            elif fam=='silver':c={1:lt if lit else md,2:lt if lit else dk,3:md if lit else dk}[e]
            elif fam=='mud':c={1:md,2:dk if r.random()>.3 else md,3:lt if along%5==0 else md}[e]
            elif fam=='stone':
                j=along%9==0;blk=(along//9)%2
                c={1:dk if j else (lt if blk else md),2:dk if j else (lt if blk else md),3:dk if j else md}[e]
            elif fam=='bamboo':
                j=along%12<2;c=dk if j else {1:lt,2:md,3:dk}[e]
            P[(x,y)]=c
    if fam=='wax':
        for x in r.sample(range(8,40),4):
            for k in (5,6,7):P[(x,k)]=md
    return P
def build(k,fam,dk,md,lt,acc,seed):
    core=Image.open(f'art/pixellab-dice/handoff_mix/{k}_face48_mix.png').convert('RGB').crop((W,W,48-W,48-W))
    out=Image.new('RGB',(48,48),INK);out.paste(core,(W,W));px=out.load()
    for (x,y),c in frame(fam,dk,md,lt,acc,seed).items():px[x,y]=c
    return out
if __name__=='__main__':
    os.makedirs('art/pixellab-dice/handoff_mix_framed',exist_ok=True)
    for i,(k,v) in enumerate(list(D.items())+list(EXTRA.items())):
        build(k,*v,i).save(f'art/pixellab-dice/handoff_mix_framed/{k}_face48_mix_framed.png')
