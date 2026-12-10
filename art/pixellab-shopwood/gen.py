"""Shop wood frame pieces: pixflux, Apollo palette forced, hard alpha. python3 art/pixellab-shopwood/gen.py <key> <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
S="pixel art, warm browns cream and rust, dark ink outline, front view, flat clean shapes, no text, no letters, no violet, "
D={'awning':(S+"a striped market stall awning strip: vertical stripes alternating cream and rust red cloth, a scalloped wavy hem along the bottom edge, a thin wooden rail along the top, seamless horizontal repeat","64x32"),
'planks':(S+"a sheet showing three separate wooden shop frame pieces on a transparent background: at the top a wide plank sign board with four nails; on the left a tall vertical wooden plank post; at the bottom a long horizontal plank counter with a row of nails along its bottom edge and square corner caps","96x96")}
k,seed=sys.argv[1],int(sys.argv[2]);d,sz=D[k];w,h=map(int,sz.split('x'))
r=A.call('create_image_pixflux',{"description":d,"width":w,"height":h,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-shopwood/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,[l for l in r.split('\n') if 'cost' in l])
