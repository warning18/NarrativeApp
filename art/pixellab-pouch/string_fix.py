"""Pouch A closed: replace the red bauble by option A's cream string ending in a small dark red tag, by code, 0 gens."""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
H=lambda s:np.array([int(s[i:i+2],16) for i in (0,2,4)],np.uint8)
a=np.array(Image.open('art/pixellab-pouch/raw/closed_0.png').convert('RGBA'));a[...,3]=np.where(a[...,3]>=128,255,0);op=a[...,3]>0
out=a.copy()
# the right silhouette is the mirror of the left one (the bauble stuck out of it)
left={y:int(np.where(op[y])[0].min()) for y in range(10,71) if op[y].any()}
for y in range(28,39):
    r=55-left[y]
    cream=[x for x in range(0,41) if tuple(a[y,x,:3])==tuple(H('E7D5B3')) and a[y,x,3]>0];edge=max(cream) if cream else -1
    for x in range(max(39,edge+1),56):                           # the disc (cream) stays; only the bauble's area is refilled
        if x<=r:
            out[y,x,:3]=H('AD7757') if y<36 else H('C09473') if False else H('AD7757');out[y,x,3]=255
        else:out[y,x]=0
    for x in range(max(39,r-2),r+1):out[y,x,:3]=H('7A4841')      # the shade band on the right edge (light from the top left)
op=out[...,3]>0;ring=op&~ndi.binary_erosion(op,structure=[[0,1,0],[1,1,1],[0,1,0]]);out[...,:3][ring]=H('090A14')
# the string: cream, from the knot on the neck over the right shoulder, with a dark shade beside it, ending in a small dark red tag
CREAM,SH=H('E7D5B3'),H('7A4841')
path=[(34,22),(35,23),(36,24),(37,25),(38,26),(39,27),(40,28),(41,29),(41,30),(42,31),(42,32),(42,33)]
for (x,y) in path:
    if y+1<72 and out[y,x+1,3]>0 and tuple(out[y,x+1,:3])!=tuple(H('090A14')):out[y,x+1,:3]=SH
for (x,y) in path:out[y,x,:3]=CREAM;out[y,x,3]=255
# the tag: 3 x 4, dark red, a darker bottom row
tag=[(41,34),(42,34),(43,34),(41,35),(42,35),(43,35),(41,36),(42,36),(43,36),(41,37),(42,37),(43,37)]
for i,(x,y) in enumerate(tag):out[y,x,:3]=H('A53030') if y<37 else H('752438');out[y,x,3]=255
for (x,y) in [(40,34),(40,35),(40,36),(40,37),(44,34),(44,35),(44,36),(44,37),(41,38),(42,38),(43,38)]:out[y,x,:3]=H('090A14');out[y,x,3]=255
# the knot: a small cream bead on the neck band where the string starts
out[22,33,:3]=CREAM;out[22,34,:3]=CREAM;out[23,34,:3]=SH
Image.fromarray(out).save('art/pixellab-pouch/closed_string.png')
cols=np.unique(out[...,:3][out[...,3]>0],axis=0);print(len(cols),'colours')
