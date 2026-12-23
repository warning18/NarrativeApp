"""Gardener attack clip: animate_image from the cleaned still padded to 64x64 (1 gen a try). python3 attack.py <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
b=io.BytesIO()
src=Image.open('art/pixellab-descent/gardener-pass/gardener_south_calm.png').convert('RGBA')
pad=Image.new('RGBA',(64,64),(0,0,0,0));pad.alpha_composite(src,(8,8));pad.save(b,'PNG')
act="the old gardener leans forward and lifts his wooden staff straight up with one hand, then slams the staff down into the ground in front of his feet, then lifts it back; the hooded head, white beard and the lantern in the other hand stay still, the body keeps the same size, no glow, no flash, no effect, no dust"
seed=int(sys.argv[1])
r=A.call('animate_image',{"action":act,"frame_count":8,"first_frame_base64":base64.b64encode(b.getvalue()).decode(),"no_background":True,"seed":seed})
jf='art/pixellab-descent/gardener-pass/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault('attack',[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l or 'job' in l])
