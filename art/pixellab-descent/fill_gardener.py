"""Fill the black corners of the Gardener plate by code: the root chamber extended to the edges by folding the picture back from the vignette circle, darkened, snapped to the plate palette. 0 gens. python3 art/pixellab-descent/fill_gardener.py"""
import numpy as np,math,json
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=np.array([H(c) for c in '090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 EBEDE9 19332D 25562E 468232 75A743 884B2B DE9E41'.split()],float)
J=json.load(open('art/pixellab-descent/jobs.json'));src=f'art/pixellab-descent/raw/gardener_{len(J["gardener"])-1}/get_image_0.png'
im=np.array(Image.open(src).convert('RGB'));out=im.copy().astype(float)
cx,cy,rx,ry=90,170,66,66
for y in range(320):
    for x in range(180):
        dx,dy=(x-cx)/rx,(y-cy)/ry;t=math.hypot(dx,dy)
        if t<=1.0 and not (abs(im[y,x].astype(int)-[9,10,20]).sum()<6 and t>.92):continue
        u=t%2;u=2-u if u>1 else u;u=0.35+min(u,1)*0.55
        # rotate the source angle a little with distance so the fold does not mirror exactly
        ang=math.atan2(dy,dx)+0.08*math.sin(t*3.1)
        sx=int(round(cx+math.cos(ang)*u*rx));sy=int(round(cy+math.sin(ang)*u*ry))
        c=im[min(319,max(0,sy)),min(179,max(0,sx))].astype(float)*0.5
        out[y,x]=c
d=((out[...,None,:]-PAL[None,None])**2*np.array([2,4,3])).sum(3);o=PAL[d.argmin(2)].astype(np.uint8)
Image.fromarray(o).save('art/pixellab-descent/handoff/plates/descent_gardener.png')
