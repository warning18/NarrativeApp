"""Slot skeletons for UX-2's layout (104x172): window x11..93 y11..99, name band y99..121, key panel y121..158."""
import numpy as np; from PIL import Image
def H(h): return np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
def skel(body,edge,win,band,panel,line):
    a=np.zeros((172,104,4),np.uint8); a[:]=H(body)
    a[0:2]=a[-2:]=H('090A14'); a[:,0:2]=a[:,-2:]=H('090A14')
    a[2:4,2:-2]=a[-4:-2,2:-2]=H(edge); a[2:-2,2:4]=a[2:-2,-4:-2]=H(edge)
    a[9:101,9:95]=H(line); a[11:99,11:93]=H(win)
    a[99:121,11:93]=H(band); a[119:160,9:95]=H(line); a[121:158,11:93]=H(panel)
    return a
S={'leather':skel('602C2C','884B2B','AD7757','2A1F2B','C09473','090A14'),
   'plate':skel('2A1F2B','394A50','884B2B','141018','AD7757','090A14')}
if __name__=='__main__':
    import os; os.makedirs('art/pixellab-cards-boosters/skelC',exist_ok=True)
    for k,a in S.items(): Image.fromarray(a).save(f'art/pixellab-cards-boosters/skelC/{k}.png')
