"""Pouch card tear: a tall narrow strip of torn-paper edge, pixflux, the five Tower paper colours forced, 1 gen. python3 art/pixellab-pouchtear/gen.py <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in 'E7E1CD C9C2A6 090A14 28283A A53030'.split()]
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pi=Image.new('RGB',(len(PAL),1))
for i,c in enumerate(PAL):pi.putpixel((i,0),c)
pi=pi.resize((len(PAL)*8,8),Image.NEAREST)
seed=int(sys.argv[1])
d="pixel art, a tall narrow vertical strip: a jagged ragged tear running straight down the middle from top to bottom, old cream paper torn apart, the two torn edges uneven and jagged with small white paper fibres sticking out, a dark black gap between the two edges, flat colours, seen straight on, no text"
r=A.call('create_image_pixflux',{"description":d,"width":32,"height":256,"no_background":True,"color_image_base64":b64(pi),"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
jf='art/pixellab-pouchtear/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault('edge',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print([l for l in r.split('\n') if 'cost' in l or 'rror' in l])
