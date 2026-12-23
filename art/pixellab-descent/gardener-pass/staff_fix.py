# Free touches on the attack strip (0 gens): redraw the staff in frames 5-8 in the brown of frames 1-4, drop loose specks in the last frame.
import numpy as np, sys
from PIL import Image
from scipy import ndimage as ndi
src,dst=sys.argv[1],sys.argv[2]
s=np.array(Image.open(src).convert('RGBA'))
fr=[s[:,i*48:(i+1)*48].copy() for i in range(8)]
def h(x):return tuple(int(x[i:i+2],16) for i in (0,2,4))
LIGHT,SHADE=h('AD7757')+(255,),h('7A4841')+(255,)
# (top x, top y, foot x, foot y) per frame 4..7
P={4:(19,29,22,45),5:(20,29,23,45),6:(20,29,23,46),7:(20,29,24,45)}
for i,(x0,y0,x1,y1) in P.items():
    f=fr[i]
    n=y1-y0
    for k in range(n+1):
        y=y0+k;x=round(x0+(x1-x0)*k/n)
        # keep the face/body: staff is in front only below the hand; do not overwrite the lantern (warm brights)
        for xx,c in ((x,LIGHT),(x+1,SHADE)):
            px=f[y,xx]
            if px[3]>0 and tuple(px[:3]) in [h('E8C170'),h('F2C14E'),h('CF573C'),h('FFF6E0'),h('BE772B'),h('DE9E41')]:continue
            f[y,xx]=c
# last frame: remove isolated specks (components of 1-4 px) below row 25
f=fr[7];a=f[...,3]>0
lab,n=ndi.label(a,structure=np.ones((3,3)))
for j in range(1,n+1):
    m=lab==j
    if m.sum()<=4:f[m]=0
Image.fromarray(np.concatenate(fr,1)).save(dst)
g=[]
for i in range(8):
    t=Image.new('RGBA',(48,48),(40,50,50,255));t.alpha_composite(Image.fromarray(fr[i]));g.append(t.resize((192,192),Image.NEAREST).convert('P'))
g[0].save('docs/art/boards/gardener-attack.gif',save_all=True,append_images=g[1:]+[g[0]],duration=100,loop=0)
W=Image.new('RGB',(192*4,192),(40,50,50))
for k,i in enumerate((4,5,6,7)):W.paste(g[i].convert('RGB'),(k*192,0))
W.resize((1152,288),Image.NEAREST).save('/tmp/fix.png')
