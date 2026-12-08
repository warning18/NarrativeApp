"""N2: an idle where the head moves too. animate_image on a 64x64 padded frame (the 48 px hero east frame 0), 8 frames = 1 gen. python3 art/pixellab-headidle/gen.py <people_calling> <src.png> <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
k,src,seed=sys.argv[1],sys.argv[2],int(sys.argv[3])
s=Image.open(src).convert('RGBA').crop((0,0,48,48));q=Image.new('RGBA',(64,64),(0,0,0,0));q.alpha_composite(s,(8,12))
r=A.call('animate_image',{"action":"an idle loop: the character stands still, breathing gently, and the head moves very subtly: it nods down a pixel and tilts a few degrees and comes back, always facing right, the face never turns away from the right, the body rises and falls slightly with the breath, the weapon and clothes stay the same","frame_count":8,"first_frame_base64":b64(q),"no_background":True,"seed":seed})
jf='art/pixellab-headidle/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l][:1])
