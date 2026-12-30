"""The 22-frame calligrapher's gesture of the 3D brush: contact strip, frames and tips JSON."""
import sys,os,json,math;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import brush3d as B
O=B.O
# (frame, phi, theta, roll, bend_x, bend_y, press, persp, stage)
K=[(0,-12,72,0,0,0,0,0.36,'in'),(2,-8,48,10,0,0,0,0.26,'in'),(4,-2,14,15,-0.1,0,0,0.10,'swing'),(5,3,6,15,-0.2,0,0.1,0.06,'lower'),
   (6,6,5,20,-0.25,0,0.6,0.05,'touch'),(7,8,5,20,-0.3,0,1.0,0.05,'press'),(8,12,6,30,-0.55,0,0.6,0.05,'pull'),(9,15,7,48,-0.62,0,0.35,0.05,'pull'),(10,18,9,65,-0.7,0,0.35,0.05,'pull'),
   (11,20,10,85,-0.65,0.05,0.2,0.05,'rise'),(12,21,10,100,-0.65,0,0.6,0.05,'rise'),(13,22,12,110,-0.7,0,1.0,0.05,'press_again'),
   (14,22,4,150,-0.55,0,0.6,0.05,'whip'),(15,6,-8,200,-0.35,0,0.35,0.06,'whip'),(16,-12,-12,240,-0.15,0,0.1,0.06,'end'),
   (17,-28,-6,260,0.3,-0.1,0,0.08,'lift_flick'),(18,-22,8,285,0.15,0,0,0.12,'lift'),(19,-12,28,305,0,0,0,0.20,'away'),(20,-4,52,330,0,0,0,0.30,'away'),(21,0,74,350,0,0,0,0.36,'away')]
FRAMES=[0,1,2,3,4,5,6,7,8,9,10,11,12,13,13.5,14,15,15.5,16,16.5,17,17.5,18,19,20,21]
def sstep(t): return t*t*(3-2*t)
def pose(f):
    for a,b in zip(K,K[1:]):
        if a[0]<=f<=b[0]:
            t=sstep((f-a[0])/float(b[0]-a[0])) if b[0]>a[0] else 0
            v=[a[i]+(b[i]-a[i])*t for i in range(1,8)]
            return v,(a[8] if t<0.5 else b[8])
    return [K[-1][i] for i in range(1,8)],K[-1][8]
os.makedirs(O,exist_ok=True)
meta=[];frames=[]
for n_,f in enumerate(FRAMES):
    (phi,theta,roll,bx,by,press,persp),stage=pose(f)
    img,tip=B.render(phi,theta,roll,(bx,by),press,persp,(64,150))
    fn=f'brush3d_f{n_:02d}.png'; Image.fromarray(img).save(O+fn); frames.append(img)
    st=None
    if 6<=f<=16: st=round((f-6)/10.0,3)
    bend=('leaving' if stage in ('lift_flick','lift') else 'dragging' if stage in ('pull','rise','press_again','whip','end') else 'pressed' if stage in ('press','touch') else 'light' if stage in ('swing','lower') else 'pointed')
    meta.append(dict(t=f,file=fn,tip_x=round(tip[0],1),tip_y=round(tip[1],1),stage=stage,bend=bend,press=round(press,2),stroke_t=st,pose=dict(lean=round(phi,1),pitch=round(theta,1),roll=round(roll,1))))
json.dump(dict(canvas=[B.W,B.H],frames=meta),open(O+'tips.json','w'),indent=1)
S=2;cols=7;rows=4
sheet=Image.new('RGBA',(B.W*S*cols,B.H*S*rows),(24,22,32,255))
for i,a in enumerate(frames):
    sheet.alpha_composite(Image.fromarray(a).resize((B.W*S,B.H*S),Image.NEAREST),((i%cols)*B.W*S,(i//cols)*B.H*S))
sheet.convert('RGB').save(O+'brush3d_contact_x2_dark.png')
print('ok',len(frames))
