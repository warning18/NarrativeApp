"""Reduce painted 128 tiles: tight-crop the tile (drop the flat outer background), resize to 128/64/48/32 (BOX), snap to the tile's own 24 main colours. Output art/handoff/die-faces/face_<style><n>_<size>.png"""
import os,sys,numpy as np
from PIL import Image
O='art/handoff/die-faces/';os.makedirs(O,exist_ok=True)
SRC={('A',1):'A_1',('B',1):'B_0',('D',1):'D_0'}
for k in 'ABD':
    for n in range(2,7):SRC[(k,n)]=f'{k}{n}_f'
def crop(im):
    a=np.array(im.convert('RGB')).astype(int);bg=a[0,0];edge=[tuple(a[0,0]),tuple(a[0,-1]),tuple(a[-1,0]),tuple(a[-1,-1])]
    # outer background: the darkest corner colour that touches the border
    m=np.zeros(a.shape[:2],bool)
    for c in set(edge):
        if sum(c)<80:m|=(a==np.array(c)).all(2)
    ys,xs=np.where(~m);return im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
def snap(im,cols):
    a=np.array(im.convert('RGBA'));rgb=a[...,:3].astype(int).reshape(-1,3)
    d=((rgb[:,None,:]-cols[None])**2).sum(2);a[...,:3]=cols[d.argmin(1)].reshape(a.shape[0],a.shape[1],3);a[...,3]=255;return Image.fromarray(a)
def tile(k,n):
    im=Image.open('art/pixellab-diefaces/raw/%s.png'%SRC[(k,n)]).convert('RGBA');return crop(im)
if __name__=='__main__':
    for (k,n) in SRC:
        t=tile(k,n);q=t.convert('RGB').quantize(24,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert('RGB')
        cols=np.unique(np.array(q).reshape(-1,3),axis=0).astype(int)
        for s in (128,64,48,32):
            r=snap(t.resize((s,s),Image.BOX if s<t.width else Image.NEAREST),cols);r.save(f'{O}face_{k}{n}_{s}.png')
        print(k,n,t.size)
