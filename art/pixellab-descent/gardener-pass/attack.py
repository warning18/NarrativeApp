"""Gardener attack clip: animate_image from the cleaned still padded to 64x64 (1 gen a try). python3 attack.py <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
b=io.BytesIO()
src=Image.open('art/pixellab-descent/gardener-pass/gardener_south_calm.png').convert('RGBA')
pad=Image.new('RGBA',(64,64),(0,0,0,0));pad.alpha_composite(src,(8,8));pad.save(b,'PNG')
act="only the wooden staff in his right hand moves: it is lifted up and back, then swung down hard in front of the body, then held low; the hooded head, the white beard, the cloak, the left hand holding the lantern and the lantern light never move or change, the body stays the same size, feet planted, no glow, no flash, no effect"
seed=int(sys.argv[1])
r=A.call('animate_image',{"action":act,"frame_count":8,"first_frame_base64":base64.b64encode(b.getvalue()).decode(),"no_background":True,"seed":seed})
jf='art/pixellab-descent/gardener-pass/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault('attack',[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l or 'job' in l])
