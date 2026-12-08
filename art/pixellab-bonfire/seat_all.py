"""Seated poses for the remaining 20 heroes: animate_image 64x64 8 frames, 1 gen each; retries when the 8 job slots are full. Sources in /tmp/srcE/<people>_<calling>.png (the current east doll). python3 art/pixellab-bonfire/seat_all.py"""
import sys,json,io,base64,os,time,subprocess
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
jf='art/pixellab-bonfire/jobs.json';J=json.load(open(jf))
for p in ('human','elf','dwarf','voidkin'):
  for c in ('warrior','mage','rogue','cleric','ranger'):
    k=f'seat_{p}_{c}'
    if k in J:continue
    s=Image.open(f'/tmp/srcE/{p}_{c}.png').convert('RGBA');q=Image.new('RGBA',(64,64),(0,0,0,0));q.alpha_composite(s,(8,12))
    for _ in range(80):
        r=A.call('animate_image',{"action":"the character sits down on the ground and ends seated, legs crossed in front, facing right, hands resting on the knees, calm","frame_count":8,"first_frame_base64":b64(q),"no_background":True,"seed":4})
        if 'job slots' in r or 'job_id' not in r:
            subprocess.run(['python3','tool/pixellab_client.py','wait','1'],capture_output=True,text=True,timeout=900);time.sleep(5);continue
        break
    J[k]=[A.field(r,'job_id')];json.dump(J,open(jf,'w'));print(k,J[k][0],flush=True)
