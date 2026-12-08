"""Bonfire still (pixflux 64x64, hero palette, 1 gen), then animate_image 8 frames (1 gen). python3 art/pixellab-bonfire/gen.py still <seed> | anim"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
jf='art/pixellab-bonfire/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
if sys.argv[1]=='still':
    pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
    r=A.call('create_image_pixflux',{"description":"pixel art campfire seen from the front: a small ring of dark grey stones, two crossed dark logs, one tall flame in orange, red and pale yellow, a few embers, dark fantasy, no smoke","width":64,"height":64,"no_background":True,"view":"low top-down","color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":int(sys.argv[2])})
    J.setdefault('still',[]).append(A.field(r,'job_id'))
else:
    s=Image.open(sys.argv[2]).convert('RGBA')
    r=A.call('animate_image',{"action":"the fire flickering: flames dancing and swaying, sparks and embers rising, the logs and stones staying still","frame_count":8,"first_frame_base64":b64(s),"no_background":True,"seed":3})
    J.setdefault('anim',[]).append(A.field(r,'job_id'))
json.dump(J,open(jf,'w'));print(sys.argv[1],list(J.values())[-1][-1])
