"""Pro-style clan fighters' idles: animate_image from the east or north still padded to 64x64, 8 frames, 1 gen each. python3 art/pixellab-style-test/idle_pro.py <east|north> id[:seed] ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
VIEW=sys.argv[1]
S=("the figure stands in side profile facing right and stays in place, " if VIEW=='east' else "the figure stands seen from behind facing away from the viewer and stays in place, ")+"it breathes slowly, only the cloth, hair, scarf or flame moves a little, "
NO=", every part of the body and every weapon keeps exactly the same shape and size in every frame, nothing appears or disappears, the feet stay exactly where they are, it never turns around, no motion blur, no sparks, no smoke, no breath puff"
X={'lantern_warden':"the cloak sways gently and the lantern glow flickers"+NO,'vigil_watcher':"the grey cloak sways gently"+NO,'mire_courtier':"the long cloak sways gently"+NO,'salt_crow':"the long hair and the feathered mantle sway gently"+NO,'cinder_blade':"the orange scarf flutters gently"+NO,'ashen_penitent':"the pale robe sways gently and the flame of the censer flickers"+NO}
jf='art/pixellab-style-test/idle_jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[2:]:
    k,_,sd=arg.partition(':');seed=int(sd or 5)
    src=Image.open(f'art/proposals/clan-pro/{k}_{VIEW}.png').convert('RGBA');w,h=src.size;ox,oy=(64-w)//2,(64-h)//2
    pad=Image.new('RGBA',(64,64),(0,0,0,0));pad.alpha_composite(src,(ox,oy))
    r=A.call('animate_image',{"action":S+X[k],"frame_count":8,"first_frame_base64":b64(pad),"no_background":True,"seed":seed})
    J.setdefault(f'{k}_{VIEW}',[]).append(dict(job=A.field(r,'job_id'),seed=seed,off=[ox,oy],size=[w,h]));json.dump(J,open(jf,'w'));print(k,VIEW,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
