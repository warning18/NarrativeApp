"""Lossless RGBA -> palette PNG for Art's own hand-off folders only (CI's qa_png_palette_test). Never run on the repo's assets/."""
import sys,glob,numpy as np
from PIL import Image
def conv(p):
    im=Image.open(p)
    if im.mode=='P': return 'already'
    a=np.array(im.convert('RGBA')); flat=a.reshape(-1,4); u,inv=np.unique(flat,axis=0,return_inverse=True)
    if len(u)>256: return f'skip ({len(u)} colours)'
    out=Image.new('P',im.size); out.putpalette([int(v) for c in u for v in c[:3]]); out.putdata(inv.reshape(-1).tolist())
    out.info['transparency']=bytes(int(c[3]) for c in u)
    out.save(p,transparency=bytes(int(c[3]) for c in u),optimize=True)
    b=np.array(Image.open(p).convert('RGBA')); assert (b==a).all(),p
    return 'ok'
n=0
for d in sys.argv[1:]:
    for p in sorted(glob.glob(d+'/**/*.png',recursive=True)):
        r=conv(p); 
        if r=='ok': n+=1
        elif r!='already': print(p,r)
print('converted',n)
