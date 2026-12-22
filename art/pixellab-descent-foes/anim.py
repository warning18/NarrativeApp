"""Descent guardian clips: animate_image from the south still padded to 64x64 (1 gen a clip of 8 frames). python3 art/pixellab-descent-foes/anim.py <idle|attack> <foe[:seed]> ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
S="the figure faces the viewer and stays in place, "
NO=", no motion blur, no slash effect, no white streaks, no sparks, the body and weapon stay the same size and colours as in the first frame, feet planted"
IDLE={'default':S+"it breathes slowly in an idle stance, the chest and shoulders rising and falling, cloth and moss swaying slightly"+NO,
'waking_finger':"the giant stone hand stays planted in the ground, the raised index finger sways slowly forward and back by a few pixels and the amber cracks pulse softly, moss swaying slightly, the base does not move"+NO}
ATT={
'moss_warden':"raises the heavy stone hammer up over its head in a wind-up leaning back, then slams it down in front of its body, leaning forward, then holds the follow-through",
'stone_sentinel':"draws the stone mace back in a wind-up, then smashes it forward and down in front of its body with the shield held forward, leaning forward, then holds the follow-through",
'stone_sentinel2':"draws the stone mace back beside its hip in a wind-up, then swings it forward in a wide arc across the front of its body and holds it low in front, the shield held up and still, leaning slightly forward",
'bone_keeper':"raises the long bone staff high over its head in a wind-up leaning back, then brings it down hard in front of its body, bony fingers gripping, leaning forward, then holds the follow-through",
'waking_finger':"the raised stone finger rises higher in a wind-up, then bends forward and slams down toward the viewer like a crushing poke, the whole hand leaning forward, then holds the follow-through",
}
if os.environ.get("NO2"):NO=", the body and weapon only in the same solid colours as the first frame, absolutely no glow, no sparks, no smoke, no dust, no white shapes, no impact flash, no explosion, no effects of any kind, always facing the viewer, feet planted"
clip=sys.argv[1];jf='art/pixellab-descent-foes/anim/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[2:]:
    foe,_,sd=arg.partition(':');seed=int(sd or 5)
    base=foe.rstrip('2');src=Image.open(f'art/proposals/descent-foes/descent_{base}_south.png').convert('RGBA');w,h=src.size
    pad=Image.new('RGBA',(64,64),(0,0,0,0));ox,oy=(64-w)//2,(64-h)//2;pad.alpha_composite(src,(ox,oy))
    act=IDLE.get(foe,IDLE['default']) if clip=='idle' else S+ATT[foe]+NO
    r=A.call('animate_image',{"action":act,"frame_count":8,"first_frame_base64":b64(pad),"no_background":True,"seed":seed})
    J.setdefault(f'{foe}_{clip}',[]).append(dict(job=A.field(r,'job_id'),seed=seed,off=[ox,oy],size=[w,h]));json.dump(J,open(jf,'w'))
    print(foe,clip,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
