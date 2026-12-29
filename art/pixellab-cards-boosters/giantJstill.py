import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from giantJ import *
import PIL.Image as I
OUT='../handoff/giant-judge-still/'; os.makedirs(OUT,exist_ok=True)
def up(a): return I.fromarray(np.kron(a,np.ones((2,2,1),np.uint8))[...,:3])
# S1: he stands still. Only the chains on his body (one slow pass, 0.8 s a frame) and the censer (1 px) show life, long pauses.
def s1(t):
    t=t%24
    fi=0
    for a,b in [(3.0,6.2),(17.0,19.4)]:
        if a<=t<b: fi=[1,0,3,0][int((t-a)/0.8)%4]
    c=1.0*bump(t,10.0,13.0)*np.sin(2*np.pi*(t-10.0)/3.0) if 10<=t<13 else 0
    return dict(cens=c),fi
# S2: lean A + D's gestures, full stop between two leans (30 s)
def s2(t):
    p=t%30
    d={}
    if p<8: d=dict(ty=3*sm(p/8),hy=4*sm(p/8-.1))
    elif 14<=p<22: q=(p-14)/8; d=dict(ty=3*sm(q),hy=4*sm(q-.1))
    d['tilt']=-2.2*bump(p,9.5,12.5)
    d['cens']=3.4*bump(p,24,28)*np.sin(2*np.pi*(p-24)/1.5)
    fi=0
    if 2<=p<6.2 or 16<=p<19.2: fi=int((p-2)/.8)%4
    return d,fi
for name,fn,T in [('S1_stands_still',s1,24),('S2_lean_with_stops',s2,30)]:
    fr=[]
    for i in range(int(T*10)):
        d,fi=fn(i/10); fr.append(up(render(d,fi)))
    fr[0].save(OUT+f'judge_{name}_360x640.gif',save_all=True,append_images=fr[1:],duration=100,loop=0,optimize=True)
    print(name,len(fr),os.path.getsize(OUT+f'judge_{name}_360x640.gif')//1024,'KB')
up(BASE).save(OUT+'judge_fixed_360x640.png')
# measure: how many pixels ever change in S1 (body parts)
base=render({},0)[...,:3]; ch=np.zeros((H,W),bool)
for i in range(240):
    d,fi=s1(i/10); ch|=(render(d,fi)[...,:3]!=base).any(2)
ys,xs=np.nonzero(ch); print('S1 max pixels changed in total',ch.sum(),'bbox',xs.min(),xs.max(),ys.min(),ys.max())
