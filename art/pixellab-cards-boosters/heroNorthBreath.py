"""Hero seen from behind (assets/visuals/heroes/doll/<race>_<calling>_north.png, 48x48): slow breath by hand.
Feet pinned, head late, whole pixels; rest pose == the original drawing. 0 generations."""
import glob,json,os,hashlib,sys
import numpy as np
from PIL import Image
SRC='/tmp/dn/assets/visuals/heroes/doll/'
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../handoff/hero-north-breath/')
PERIOD=6800
def sm(t): return .5-.5*np.cos(2*np.pi*(t%1))
def calm(a,lo,hi):
    best=None
    for y in range(lo,hi):
        d=np.abs(a[y].astype(int)-a[y-1].astype(int)).sum()
        if best is None or d<best[0]: best=(d,y)
    return best[1]
def states(a):
    ys=np.nonzero(a[...,3]>0)[0]; y0,y1=ys.min(),ys.max()
    h=y1-y0+1
    b1=calm(a,y0+int(h*.28),y0+int(h*.38))     # neck
    b2=calm(a,y0+int(h*.52),y0+int(h*.62))     # waist
    b3=y1-7                                       # feet still below
    b3=calm(a,y1-9,y1-5)
    lag={'head':.14,'sh':0.0,'skirt':.08}
    seq=[]
    N=200
    for i in range(N):
        p=i/N
        offs=(int(round(sm(p-lag['head']))),int(round(sm(p-lag['sh']))),int(round(sm(p-lag['skirt']))))
        seq.append(offs)
    return (y0,y1,b1,b2,b3),seq
def build(a,off,bounds):
    y0,y1,b1,b2,b3=bounds
    oh,osh,osk=off
    out=np.zeros_like(a)
    bands=[(0,b1,oh),(b1,b2,osh),(b2,b3,osk),(b3,a.shape[0],0)]
    for lo,hi,o in bands:
        for y in range(lo,hi):
            sy=y-o               # o=1: the band sinks one pixel
            if 0<=sy<a.shape[0]: out[y]=a[sy]
    return out
def main():
    os.makedirs(OUT,exist_ok=True)
    timing={}
    for f in sorted(glob.glob(SRC+'*_north.png')):
        name=os.path.basename(f)[:-4]
        a=np.array(Image.open(f).convert('RGBA'))
        bounds,seq=states(a)
        # run-length the sequence into frames
        frames=[];durs=[];keys=[]
        for o in seq:
            if keys and keys[-1]==o: durs[-1]+=PERIOD//len(seq)
            else: keys.append(o); durs.append(PERIOD//len(seq))
        if len(keys)>1 and keys[0]==keys[-1]:      # wrap: merge last run into first
            keys.pop(); durs[0]+=durs.pop()
        uniq=[];idx=[]
        for k in keys:
            if k not in uniq: uniq.append(k)
            idx.append(uniq.index(k))
        strip=np.concatenate([build(a,k,bounds) for k in uniq],1)
        Image.fromarray(strip).save(OUT+f'{name}_breath_{len(uniq)}f.png')
        timing[name]={'frame_w':48,'frames':len(uniq),'order':idx,'ms':durs,'bounds_rows':{'neck':bounds[2],'waist':bounds[3],'feet_still_from':bounds[4]}}
    json.dump(timing,open(OUT+'timing.json','w'),indent=1)
    print(len(timing),'heroes; frames per hero:',sorted(set(v['frames'] for v in timing.values())))
if __name__=='__main__': main()
