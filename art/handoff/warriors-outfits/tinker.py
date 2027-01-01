from PIL import Image
import numpy as np
from scipy import ndimage as ndi
o=np.array(Image.open('art/handoff/warriors-8views/troll_blue_horns_final2/troll_south.png').convert('RGBA')).astype(int)
n=np.array(Image.open('art/handoff/warriors-outfits/troll_inker_raw.png').convert('RGBA')).astype(int)
CUT=27
f=o.copy()
D=np.abs(o[...,:3]-n[...,:3]).sum(-1)
cl=((D>30)|(o[...,3]!=n[...,3]))&(n[...,3]>0)
cl[:CUT]=False
# keep cloak only as the connected mass of those pixels in the torso zone (rows CUT..44)
cl[45:]=False
# fill small holes
cl=ndi.binary_closing(cl,iterations=1)&(n[...,3]>0); cl[:CUT]=False; cl[45:]=False
ys,xs=np.where(cl)
lum=n[...,:3].sum(-1)
ramp=[(18,20,28),(28,30,40),(40,42,54)]
edge=(96,138,190)
dark=(8,10,16)
for y,x in zip(ys,xs):
    L=lum[y,x]
    if L<120: c=dark
    else: c=ramp[0] if L<260 else ramp[1] if L<340 else ramp[2]
    f[y,x]=(*c,255)
# steel-blue thin edge: cloak pixels touching the outline/outside at the bottom hem and the top shoulders
m=cl.copy()
er=ndi.binary_erosion(m)
bd=m&~er
darkm=m&(f[...,:3].sum(-1)<60)
ring=ndi.binary_dilation(darkm&bd)&m&~darkm
for y,x in zip(*np.where(ring)): f[y,x]=(*edge,255)
# outline around the cloak where it extends past the still
al=f[...,3]>0
# hair from the still pasted over the cloak
HC={(52,55,78),(44,46,68),(36,38,58),(78,82,112),(92,98,130),(30,32,50),(72,76,106),(94,100,134)}
for y in range(64):
    for x in range(64):
        if o[y,x,3]>0 and tuple(o[y,x,:3]) in HC: f[y,x]=o[y,x]
Image.fromarray(f.astype('uint8')).save('art/handoff/warriors-outfits/troll_inker.png')
print('rows',np.where(f[...,3]>0)[0].min(),np.where(f[...,3]>0)[0].max(),'head rows<27 diff',int((np.abs(o[:CUT]-f[:CUT]).sum(-1)>0).sum()))
b=Image.new('RGBA',(64,64),(28,38,66,255));b.alpha_composite(Image.fromarray(f.astype('uint8')));b.resize((512,512),Image.NEAREST).save('/tmp/trs/ti.png')
