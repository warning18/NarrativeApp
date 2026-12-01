"""Animate the leaf (flutter) and the smoke puff: animate_image, 64x64 padded frame, 8 frames = 1 gen each. python3 art/pixellab-particles/anim.py"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
R='art/pixellab-particles/raw/'
J={'leaf_flutter':('leaf1',"a leaf fluttering and tumbling as it falls, swaying side to side and turning in the air"),'smoke_rise':('smoke',"a puff of smoke rising slowly, swelling and fading away")}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
jf='art/pixellab-particles/jobs_anim.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
for k,(src,act) in J.items():
    s=Image.open(f'{R}w1_{src}/get_image_0.png').convert('RGBA');c=Image.new('RGBA',(64,64),(0,0,0,0));c.alpha_composite(s,((64-s.width)//2,(64-s.height)//2))
    r=A.call('animate_image',{"action":act,"frame_count":8,"first_frame_base64":b64(c),"no_background":True,"seed":7})
    jobs[k]=[A.field(r,'job_id'),r[:200]];print(k,jobs[k][0],flush=True);json.dump(jobs,open(jf,'w'))
