"""Heal aura redraw: still 96x96 (pixflux, Apollo), then animate_image. python3 art/pixellab-heal/gen.py still|anim [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-heal/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
mode=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 71
if mode=='still':
    d="pixel art, transparent background, seen from the front, a gentle rain of thin soft pale green and pale gold light streaks falling from the top of the picture to the bottom, many thin vertical lines, delicate and widely spaced, with tiny sparkles and a soft green glow patch on the ground at the bottom, no character, no text"
    r=A.call('create_image_pixflux',{"description":d,"width":96,"height":96,"no_background":True,"color_image_base64":b64(pal),"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
else:
    f=Image.open('art/pixellab-heal/raw/still.png').convert('RGBA')
    r=A.call('animate_image',{"action":"the thin soft streaks of light slowly fall downward and fade as they land in tiny sparkles, gentle and sparse","frame_count":8,"first_frame_base64":b64(f),"no_background":True,"seed":seed})
J.setdefault(mode,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(mode,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
