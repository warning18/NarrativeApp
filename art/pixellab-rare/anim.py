"""Rare merchants: animate the keeper alone (animate_image, 8 frames, 1 gen). python3 art/pixellab-rare/anim.py <scribe|knot|reli> <idle|walk> [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
R='art/pixellab-rare/raw/'
SRC={'scribe':R+'t_scribe_red.png','knot':R+'keeper_knot_0.png','reli':R+'t_reli_0.png'}
ACT={('scribe','idle'):"the thin hooded figure stands still breathing slowly, the robe and sleeves moving a little, the quill hand twitching slightly, feet planted",
('scribe','walk'):"the thin hooded figure walks steadily to the right in side view with a clear alternating stride, the long robe swaying",
('knot','idle'):"the small seated hooded figure sits still breathing slowly, the hands moving as if tying a thread, the thread trailing",
('knot','walk'):"the small hooded figure shuffles steadily to the right in side view, the wide cloak hem swaying, small steps",
('reli','idle'):"the very tall hooded figure stands perfectly still, the long cloak folds barely moving as it breathes slowly",
('reli','walk'):"the very tall hooded figure glides slowly to the right in side view with slow steady steps, the long cloak swaying"}
k,clip=sys.argv[1],sys.argv[2];seed=int(sys.argv[3]) if len(sys.argv)>3 else 5
im=Image.open(SRC[k]).convert('RGBA')
if im.size!=(64,64):
    pad=Image.new('RGBA',(64,64),(0,0,0,0));pad.alpha_composite(im,((64-im.width)//2,(64-im.height)//2));im=pad
r=A.call('animate_image',{"action":ACT[(k,clip)],"frame_count":8,"first_frame_base64":b64(im),"no_background":True,"seed":seed})
jf='art/pixellab-rare/anim_jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(f'{k}_{clip}',[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(k,clip,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
