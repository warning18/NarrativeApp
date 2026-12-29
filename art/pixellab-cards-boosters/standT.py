"""Titan standing draft (still), by hand: the reaching hand/forearm removed, the hanging left arm mirrored onto the right, the middle painted. 0 generations."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import giantT as T_
B=T_.BASE
def v1(y0=100):
    o=B.copy()
    for y in range(y0,228):
        for x in range(90,180): o[y,x]=B[y,179-x]
    for y in range(36,y0):
        for x in range(126,180): o[y,x]=B[y,179-x]
    return o
if __name__=='__main__':
    o=v1()
    Image.fromarray(np.kron(o[:240],np.ones((2,2,1),np.uint8))[...,:3]).save('/tmp/tstand1.png')
