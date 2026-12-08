"""N2 batch: head-animated idle for every hero (25). 1 gen each; retries when the 8 job slots are full. Sources /tmp/idlesrc/<people>_<calling>.png (idle east strip, frame 0 used)."""
import sys,json,io,base64,os,subprocess,time,re
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
src=open('art/pixellab-headidle/gen.py').read()
ACTION=re.search(r'"action":"(.*?)","frame_count"',src).group(1)
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
jf='art/pixellab-headidle/jobs.json';J=json.load(open(jf))
for p in ('human','elf','dwarf','orc','voidkin'):
  for c in ('warrior','mage','rogue','cleric','ranger'):
    k=f'{p}_{c}'
    if k in J:continue
    s=Image.open(f'/tmp/idlesrc/{k}.png').convert('RGBA').crop((0,0,48,48));q=Image.new('RGBA',(64,64),(0,0,0,0));q.alpha_composite(s,(8,12))
    for _ in range(80):
        r=A.call('animate_image',{"action":ACTION,"frame_count":8,"first_frame_base64":b64(q),"no_background":True,"seed":6})
        if 'job_id' not in r or 'job slots' in r:
            subprocess.run(['python3','tool/pixellab_client.py','wait','1'],capture_output=True,text=True,timeout=900);time.sleep(5);continue
        break
    J[k]=[A.field(r,'job_id')];json.dump(J,open(jf,'w'));print(k,flush=True)
