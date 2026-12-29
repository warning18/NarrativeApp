import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from giantJ import *
import PIL.Image as I
from collections import Counter
def hand_made():
    b=BASE.copy(); o=b.copy()
    for y in range(100,262):
        for x in range(0,90): o[y,x]=b[y,179-x]
    # the second censer (mirror) on the left: its bowl rows take the cloth below it, its rope the cloth beside it
    for x in range(52,80):
        for y in range(137,164): o[y,x]=o[164,x]
    for y in range(120,137):
        for x in range(52,80):
            r,g,bb=[int(v) for v in o[y,x,:3]]
            if r>bb+8 and r>=g:
                for dx in (-5,-4,-3,3,4,5,6,7):
                    pr,pg,pb=[int(v) for v in o[y,x+dx,:3]]
                    if not(pr>pb+8 and pr>=pg): o[y,x]=o[y,x+dx]; break
    return o
if __name__=='__main__':
    o=hand_made()
    I.fromarray(o).convert('RGB').save('/tmp/stand_hm.png')
    I.fromarray(np.kron(o,np.ones((3,3,1),np.uint8))[300:900,0:540,:3]).save('/tmp/stand_hm_zoom.png')
