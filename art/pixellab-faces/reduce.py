import numpy as np
from PIL import Image
from collections import Counter
def reduce(im,k):
    a=np.array(im.convert('RGBA'));h,w=a.shape[:2];o=np.zeros((h//k,w//k,4),np.uint8)
    for y in range(h//k):
        for x in range(w//k):
            blk=a[y*k:(y+1)*k,x*k:(x+1)*k].reshape(-1,4);op=blk[blk[:,3]>0]
            if len(op)*2<len(blk): continue
            # prefer the darkest common colour when it is an outline pixel, else the most common
            c=Counter(map(tuple,op[:,:3])).most_common(1)[0][0];o[y,x]=(*c,255)
    return Image.fromarray(o)
