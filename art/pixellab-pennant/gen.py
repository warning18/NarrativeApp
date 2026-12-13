"""Burning pennant: still 180x32 (pixflux, Apollo), then animate_image 8 frames. python3 art/pixellab-pennant/gen.py still|anim [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-pennant/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
mode=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 7
if mode=='still':
    d="pixel art, a long horizontal crimson cloth pennant banner seen straight on, a swallow-tail notch at the right end, plain calm flat deep red cloth in the middle with a darker red fold line, the top edge burning with small orange and yellow flames licking upward, charred dark edge, transparent background, no text, no symbol"
    r=A.call('create_image_pixflux',{"description":d,"width":180,"height":32,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
    J.setdefault('still',[]).append(A.field(r,'job_id'))
else:
    f=Image.open('art/pixellab-pennant/raw/still.png').convert('RGBA')
    r=A.call('animate_image',{"action":"the flames along the top edge of the pennant flicker and dance upward, the cloth stays still","frame_count":8,"first_frame_base64":b64(f),"no_background":True,"seed":seed})
    J.setdefault('anim',[]).append(A.field(r,'job_id'))
json.dump(J,open(jf,'w'));print(mode,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],r[:200] if 'job_id' not in r else '')
