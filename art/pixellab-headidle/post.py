"""Post: hard alpha, remove detached specks (<9 px, not part of the body), crop the 64 canvas back to 48 (hero at x8,y12), strips of 9 frames, drift score vs frame 0."""
import json,os,numpy as np
from PIL import Image
from scipy import ndimage
J=json.load(open('art/pixellab-headidle/jobs.json'))
os.makedirs('art/pixellab-headidle/final',exist_ok=True)
def clean(im):
    a=np.array(im.convert('RGBA'));a[...,3]=np.where(a[...,3]>=128,255,0)
    lab,n=ndimage.label(a[...,3]>0,structure=np.ones((3,3)))
    if n>1:
        sizes=ndimage.sum(np.ones_like(lab),lab,range(1,n+1));big=1+int(np.argmax(sizes))
        for i in range(1,n+1):
            if i!=big and sizes[i-1]<9:a[lab==i]=0
    return Image.fromarray(a)
score={}
for k,v in J.items():
    d=f'art/pixellab-headidle/raw/{k}_{len(v)-1}'
    fr=[clean(Image.open(f'{d}/f{i}.png')).crop((8,12,56,60)) for i in range(9)]
    m0=ndimage.binary_dilation(np.array(fr[0])[...,3]>0,structure=np.ones((3,3)),iterations=3)
    for i in range(9):
        a=np.array(fr[i]);a[~m0]=0;fr[i]=Image.fromarray(a)
    S=Image.new('RGBA',(48*9,48))
    for i,f in enumerate(fr):S.paste(f,(48*i,0))
    S.save(f'art/pixellab-headidle/final/{k}_idle_head_east.png')
    f0=np.array(fr[0]).astype(int);sc=[]
    for f in fr[1:]:
        a=np.array(f).astype(int);m=(a[...,3]>0)|(f0[...,3]>0)
        sc.append((np.abs(a[...,:3]-f0[...,:3]).sum(2)*m).sum()/max(1,m.sum()))
    score[k]=round(float(np.mean(sc)),1)
for k,s in sorted(score.items(),key=lambda kv:-kv[1]):print(k,s)
