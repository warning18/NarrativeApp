"""Venom slash motion: animate_image 8 frames at 96x96 (2 gens). python3 art/pixellab-venom/anim.py <still.png> <seed> <label>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
ACT=os.environ.get("ACT") or "the dark venom blade slash sweeps fast from the upper right down to the lower left across the picture, stretching out as it cuts, the green edge glowing bright, then the blade fades into green venom that drips and falls down, only the blade and the venom, no hands, no character, no sparks, no white flash"
src=Image.open(sys.argv[1]).convert('RGBA');seed=int(sys.argv[2])
r=A.call('animate_image',{"action":ACT,"frame_count":8,"first_frame_base64":b64(src),"no_background":True,"seed":seed})
jf='art/pixellab-venom/jobs.json';J=json.load(open(jf));J.append({'kind':'anim','seed':seed,'label':sys.argv[3],'job':A.field(r,'job_id')});json.dump(J,open(jf,'w'));print(sys.argv[3],[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
