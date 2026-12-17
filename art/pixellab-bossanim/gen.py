"""Boss animation test: animate_image from the fight sprite padded to 64x64 (1 gen a clip of 8 frames). python3 art/pixellab-bossanim/gen.py <foe> <idle|attack> [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
ACT={'idle':"the figure breathes slowly in an idle stance, the chest and shoulders rising and falling, the cape and clothes swaying slightly, feet planted and not moving",
'attack':"the figure stays in side profile always facing left and never turns to face the viewer, it raises its sword up and back over the shoulder in a wind-up, then swings the sword forward and down to the left in a fast slash, leaning into the swing with its left foot stepping forward, then holds the follow-through still facing left"}
foe,clip=sys.argv[1],sys.argv[2];seed=int(sys.argv[3]) if len(sys.argv)>3 else 5;VIEW=os.environ.get('VIEW','west')
if VIEW=='south':
    ACT={'idle':"the figure breathes slowly in an idle stance facing the viewer, the chest and shoulders rising and falling, the cape and clothes swaying slightly, feet planted and not moving",'attack':"the figure faces the viewer, raises its sword up over its head in a wind-up leaning back, then brings the sword down diagonally in front of its body in a strike toward the viewer, leaning forward, then holds the sword low in the follow-through, the sword stays exactly the same size and shape as in the first frame and is never enlarged, solid grey blade, no motion blur, no slash effect, no white streaks, feet planted"}
src=Image.open(f'assets/visuals/boss_south/{foe}.png' if VIEW=='south' else f'assets/visuals/fighters/{foe}_idle_west.png').convert('RGBA');w,h=src.size
pad=Image.new('RGBA',(64,64),(0,0,0,0));ox,oy=(64-w)//2,(64-h)//2+ (0);pad.alpha_composite(src,(ox,oy))
r=A.call('animate_image',{"action":ACT[clip],"frame_count":8,"first_frame_base64":b64(pad),"no_background":True,"seed":seed})
jf='art/pixellab-bossanim/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(f'{foe}_{clip}'+('_south' if VIEW=='south' else ''),[]).append(dict(job=A.field(r,'job_id'),seed=seed,off=[ox,oy]));json.dump(J,open(jf,'w'));print(foe,clip,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
