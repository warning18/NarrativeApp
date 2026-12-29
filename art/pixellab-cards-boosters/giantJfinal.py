import sys,json,hashlib,os;sys.path.insert(0,os.path.dirname(__file__))
from giantJ import *
import PIL.Image as I
T=24.0; STEP=0.1
def final(t):
    p=(t%T)
    a=sm(p/8.0)                        # lean forward and back, three times in the loop is too much: once per 8 s
    d=dict(ty=3*a,hy=4*sm(p/8.0-.1))
    d['ty']+=0
    # gestures "now and then": head tilt around 10-13 s, censer swing around 17-21.5 s (torso nearly at rest then)
    d['tilt']=-2.2*bump(p,9.5,13.0)
    d['cens']=3.4*bump(p,17.0,21.5)*np.sin(2*np.pi*(p-17.0)/1.5)
    return d
out='../handoff/giant-judge-final/'; os.makedirs(out,exist_ok=True)
uniq={}; seq=[]
for i in range(int(T/STEP)):
    t=i*STEP; im=render(final(t),chain_frame(t))
    h=hashlib.md5(im.tobytes()).hexdigest()
    if h not in uniq:
        uniq[h]=len(uniq); I.fromarray(im).convert('RGB').save(out+f'judge_f{uniq[h]:03d}.png')
    seq.append(uniq[h])
json.dump({'loop_ms':int(T*1000),'step_ms':int(STEP*1000),'size':[180,320],'frames':len(uniq),'sequence':seq,
 'note':'frame i of the sequence is shown at i*step_ms; replaces judge_base + judge_chains_sway_4f + judge_head; ledge and plate are inside every frame, nothing else moves'},open(out+'timing.json','w'))
print(len(uniq),'unique frames')
fr=[I.fromarray(np.kron(render(final(i*STEP),chain_frame(i*STEP)),np.ones((2,2,1),np.uint8))[...,:3]) for i in range(int(T/STEP))]
fr[0].save(out+'judge_final_360x640.gif',save_all=True,append_images=fr[1:],duration=100,loop=0,optimize=True)
