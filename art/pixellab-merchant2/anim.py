"""Caped keeper holding the banner: animate_image from the 64x84 composite padded to 64x96. python3 art/pixellab-merchant2/anim.py idle|walk [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
ACT={'idle':"the hooded figure stands in place breathing slowly, the chest and cape rising and falling a little, the hand keeps holding the tall banner pole upright and still, the banner hangs still, feet planted",
'walk':"the hooded figure walks steadily to the right with a clear alternating leg stride, the cape swaying, the hand carrying the tall banner pole upright, the banner hanging from the pole"}
clip=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 5
c=Image.open('art/handoff/merchant-new/concept_keeper_with_banner_64x84.png').convert('RGBA')
pad=Image.new('RGBA',(64,96),(0,0,0,0));pad.alpha_composite(c,(0,96-84))
r=A.call('animate_image',{"action":ACT[clip],"frame_count":8,"first_frame_base64":b64(pad),"no_background":True,"seed":seed})
jf='art/pixellab-merchant2/anim_jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(clip,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(clip,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
