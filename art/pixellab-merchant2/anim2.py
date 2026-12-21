"""Keeper alone (no pole, no banner): animate_image from the 48x48 keeper padded to 64x64. python3 art/pixellab-merchant2/anim2.py idle|walk [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
ACT={'idle':"the hooded figure stands in place breathing slowly, the chest and cape rising and falling a little, feet planted",
'walk':"the hooded figure walks steadily to the right in side view with a clear alternating leg stride, the cape and backpack swaying, one arm forward"}
clip=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 5
k=Image.open('/tmp/keeper_clean.png').convert('RGBA') if os.path.exists('/tmp/keeper_clean_eyes.png')==False else Image.open('/tmp/keeper_clean_eyes.png').convert('RGBA')
pad=Image.new('RGBA',(64,64),(0,0,0,0));pad.alpha_composite(k,(8,8))
r=A.call('animate_image',{"action":ACT[clip],"frame_count":8,"first_frame_base64":b64(pad),"no_background":True,"seed":seed})
jf='art/pixellab-merchant2/anim2_jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(clip,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(clip,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
