"""Clan fighter idles: animate_image from the east still padded to 64x64 (8 frames, 1 gen each). python3 art/pixellab-clan-fighters/idle.py id[:seed] ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
VIEW=os.environ.get("VIEW","east")
S="the figure stands in side profile facing right and stays in place, it breathes slowly, the chest and shoulders rising and falling a little, " if VIEW=="east" else "the figure stands seen from behind facing away from the viewer and stays in place, it breathes slowly, the shoulders rising and falling a little, "
NO=", it never turns around, feet planted, no motion blur, no sparks, no new objects, the figure stays the same size and colours as in the first frame"
X={'lantern_warden':"the hanging lantern swings slightly and the cloak sways"+NO,'vigil_watcher':"the grey cloak sways gently and the staff stays upright"+NO,'mire_courtier':"the long coat and cloak sway gently"+NO,'salt_crow':"the feathered mantle and the sash sway gently"+NO,'cinder_blade':"the orange scarf flutters gently"+NO,'ashen_penitent':"the pale robe sways gently and the flame of the censer flickers"+NO}
jf='art/pixellab-clan-fighters/idle/jobs.json' if VIEW=='east' else 'art/pixellab-clan-fighters/idle/jobs_north.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[1:]:
    k,_,sd=arg.partition(':');seed=int(sd or 5)
    src=Image.open(f'art/proposals/clan-fighters/{k}_{VIEW}.png').convert('RGBA');w,h=src.size;ox,oy=(64-w)//2,(64-h)//2
    pad=Image.new('RGBA',(64,64),(0,0,0,0));pad.alpha_composite(src,(ox,oy))
    r=A.call('animate_image',{"action":S+X[k],"frame_count":8,"first_frame_base64":b64(pad),"no_background":True,"seed":seed})
    J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,off=[ox,oy],size=[w,h]));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
