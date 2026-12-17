"""Boss/warden south-view clips: animate_image from boss_south/<id>.png padded to 64x64 (1 gen a clip). python3 art/pixellab-bossanim/gen_all.py <idle|attack> <foe[:seed]> ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
S="the figure faces the viewer and stays in place, "
NO=", no motion blur, no slash effect, no white streaks, feet planted"
if os.environ.get("NO2"):NO=", the body and weapon only in solid colours, no glow, no sparks, no smoke, no white shapes, no effects, always facing the viewer, feet planted"
IDLE={'default':S+"it breathes slowly in an idle stance, the chest and shoulders rising and falling, clothes and cloth swaying slightly"+NO}
ATT={
'inquisition_legate':"raises the sword up over its head in a wind-up leaning back, then brings the sword down diagonally in a strike, leaning forward, then holds the follow-through",
'void_sovereign':"raises both arms wide with its cape flaring open, then thrusts both hands forward at the viewer, leaning forward, then holds the pose",
'rat_matriarch':"rears up and lunges forward with its mouth wide open to bite, front paws raised, then settles back",
'dock_overseer':"raises a fist up in a wind-up then punches down hard in front of its body, leaning forward, then holds",
'smuggler_captain':"swings the lantern back then forward in a hard swing at the viewer, leaning forward, then holds",
'plague_hound':"crouches back then lunges forward with its jaws snapping wide, then holds the lunge",
'kroll_the_branded':"raises the iron brand up in a wind-up then swings it down hard in front of its body, leaning forward, then holds",
'brine_jack':"swings its right arm back in a wind-up then drives it forward in a heavy blow, leaning forward, then holds",
'hollow_court_zealot':"raises one hand and thrusts it forward at the viewer in a cursing gesture, hood shaking, leaning forward, then holds",
'hollow_court_inquisitor':"raises the staff high in a wind-up then slams it down in front of its body, leaning forward, then holds",
'knell_keeper':"draws both hands back then lunges forward with clawed hands reaching at the viewer, then holds",
'horn_taker':"leans back then thrusts one fist forward at the viewer, the tail swinging, always facing the viewer, then holds",
'purifier_vell':"swings both flaming torches back then forward in wide arcs toward the viewer, leaning forward, then holds",
'strand_colossus':"raises both massive fists above its head in a wind-up then slams them down in front of its body, leaning forward, then holds",
'glass_shepherd':"draws the crook staff back then thrusts it forward at the viewer, leaning forward, then holds",
'white_admiral':"raises the sabre in a wind-up over its head then cuts it down diagonally across its body, leaning forward, then holds",
'tear_spawn':"raises both clawed hands and slashes them down in front of its body, leaning forward, then holds",
'void_manifestation':"swells up bigger and then surges forward at the viewer, its arms reaching out, then holds",
'inquisition_penitent':"swings the chain back in a wind-up then whips it forward at the viewer, leaning forward, then holds"}
clip=sys.argv[1];jf='art/pixellab-bossanim/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[2:]:
    foe,_,sd=arg.partition(':');seed=int(sd) if sd else 5
    src=Image.open(f'assets/visuals/boss_south/{foe}.png').convert('RGBA');w,h=src.size
    pad=Image.new('RGBA',(64,64),(0,0,0,0));ox,oy=(64-w)//2,(64-h)//2;pad.alpha_composite(src,(ox,oy))
    act=IDLE['default'] if clip=='idle' else S+"it "+ATT[foe]+NO
    r=A.call('animate_image',{"action":act,"frame_count":8,"first_frame_base64":b64(pad),"no_background":True,"seed":seed})
    key=f'{foe}_{clip}_south';J.setdefault(key,[]).append(dict(job=A.field(r,'job_id'),seed=seed,off=[ox,oy]));json.dump(J,open(jf,'w'))
    print(key,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
