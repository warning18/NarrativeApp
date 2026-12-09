"""Boss showpieces for foe skills: 96x96 stills (pixflux, Apollo, lineless) then animate_image 8 frames (2 gens). python3 art/pixellab-skillfx/boss.py still|anim [keys]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-skillfx/jobs_boss.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
P={
'eclipse':("pixel art an eclipse: a perfectly black disc covering a bright pale gold ring of light with thin rays, dark violet glow around it, no character","the black disc slowly sliding across the ring, the golden corona flaring brighter around it, rays pulsing, then the light fading"),
'brood':("pixel art a swarm of many small dark brown rats with red eyes scurrying and leaping toward the centre from all sides, a dust cloud, no character","the swarm of rats rushing inward and piling over the centre, scurrying and leaping, then scattering"),
'bonestorm':("pixel art a whirlwind storm of white bones, skull fragments and ribs swirling in a spiral with grey dust, no character","the bones whirling faster in a spiral storm, flying outward, then falling and settling")}
mode=sys.argv[1];keys=sys.argv[2:] or list(P)
for k in keys:
    if mode=='still':
        r=A.call('create_image_pixflux',{"description":P[k][0],"width":96,"height":96,"no_background":True,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":41})
        J.setdefault(k+'_still',[]).append(A.field(r,'job_id'))
    else:
        f=Image.open(f'art/pixellab-skillfx/raw/boss/{k}_still.png').convert('RGBA')
        r=A.call('animate_image',{"action":P[k][1],"frame_count":8,"first_frame_base64":b64(f),"no_background":True,"seed":5})
        J.setdefault(k+'_anim',[]).append(A.field(r,'job_id'))
    json.dump(J,open(jf,'w'));print(k,mode,[l for l in r.split('\n') if 'cost' in l],flush=True)
