"""Spell card ground 96x64, calm Apollo subset forced. python3 art/pixellab-spellground/gen.py seed:strength ... (strength 0 = no init)"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
import numpy as np
sys.path.insert(0,'/tmp')
H="1E1D39 402751 241527 172038 253A5E 394A50 577277 819796 202E37 151D28 090A14 A8B5B2".split()
C=np.array([[int(h[i:i+2],16) for i in (0,2,4)] for h in H],np.uint8)
pal=Image.new('RGBA',(len(H)*16,16))
for i,c in enumerate(C):pal.paste(tuple(int(v) for v in c)+(255,),(i*16,0,i*16+16,16))
pal.convert('RGB').save('art/pixellab-spellground/palette.png')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
o=np.array(Image.open('/tmp/spell_orig.png').convert('RGB')).astype(int)
idx=((o[:,:,None,:]-C[None,None].astype(int))**2).sum(-1).argmin(-1)
init=Image.fromarray(C[idx]);init.save('art/pixellab-spellground/init.png')
D="pixel art texture seen straight on filling the whole picture edge to edge, an old inked spellbook page in dark navy slate and muted dark purple with a thin frame of grey slate ink and small corner flourishes, faint ruled lines and tiny star marks and ink blots only at the edges and corners, the centre plain calm and low contrast so a scroll emblem can sit on it, no objects in the middle, no text"
jf='art/pixellab-spellground/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else []
for a in sys.argv[1:]:
    s,st=[int(x) for x in a.split(':')]
    p={"description":D,"width":96,"height":64,"no_background":False,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":s}
    if st:p["init_image_base64"]=b64(init);p["init_image_strength"]=st
    r=A.call('create_image_pixflux',p);J.append({'job':A.field(r,'job_id'),'seed':s,'st':st});json.dump(J,open(jf,'w'));print(a,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
