import numpy as np
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
src=Image.open('/tmp/np/docs/feedback/goblin-ref/south.png').convert('RGBA')
a=np.array(src); rgb=a[...,:3].astype(int)
L=(0.3*rgb[...,0]+0.59*rgb[...,1]+0.11*rgb[...,2])
INK=H('090A14')
G=[H('19332D'),H('25562E'),H('468232'),H('75A743')]
W=[H('19332D'),H('4D2B32'),H('7A4841'),H('AD7757')]
out=np.zeros(a.shape[:2]+(3,),np.uint8)
greenish=None
def ramp(R,l,cuts):
    return R[sum(l>c for c in cuts)]
H_,W_=L.shape
for y in range(H_):
    for x in range(W_):
        l=L[y,x]
        if a[y,x,3]==0: continue
        if rgb[y,x].sum()<60: out[y,x]=INK
        elif l>170: out[y,x]=H('E7D5B3')
        elif (15<=y<=38) or (39<=y<=45 and (x<=21 or x>=39)):
            out[y,x]=ramp(G,l,[45,100,160])
        else:
            out[y,x]=ramp(W,l,[48,70,100])
a[...,:3]=out
Image.fromarray(a).save('/tmp/gh/base.png')
