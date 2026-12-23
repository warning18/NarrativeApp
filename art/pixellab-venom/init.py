"""Code composite of Backstab (fx_pierce) and Poison Blade (fx_poison) as the init image of the venom slash, 96x96."""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
S='art/handoff/skillfx/strips/'
def frame(n,i):
    s=Image.open(f'{S}fx_{n}.png').convert('RGBA');w=s.width//9;return s.crop((i*w,0,(i+1)*w,s.height))
sp=frame('pierce',1).resize((120,120),Image.NEAREST);a=np.array(sp)[...,3]>0
ys,xs=np.where(a);sp=sp.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1));m=np.array(sp)[...,3]>0
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
edge=m&~ndi.binary_erosion(m,iterations=2);inner=m&~edge
out=np.zeros(m.shape+(4,),np.uint8);out[inner]=H('241527')+(255,);out[edge]=H('A8CA58')+(255,)
sl=Image.fromarray(out)
C=Image.new('RGBA',(96,96),(0,0,0,0));sl=sl.resize((70,int(70*sl.height/sl.width)),Image.NEAREST) if sl.width>70 else sl
C.alpha_composite(sl,(13,4))
pz=frame('poison',1);pa=np.array(pz);dr=pa[44:64,:,:]            # the dripping lower part of the cloud
d=Image.fromarray(dr).resize((int(dr.shape[1]*1.2),int(dr.shape[0]*1.2)),Image.NEAREST)
# recolour the drips green
x=np.array(d);op=x[...,3]>0;x[op,:3]=H('468232');x[op&(x[...,0]>0)&(np.arange(x.shape[0])[:,None]<6).repeat(x.shape[1],1),:3]=H('75A743');d=Image.fromarray(x)
C.alpha_composite(d,(10,66))
C.save('art/pixellab-venom/init.png');print(C.size,sl.size,d.size)
bg=Image.new('RGBA',(96,96),(40,45,50,255));bg.alpha_composite(C);bg.resize((288,288),Image.NEAREST).save('/tmp/init.png')
