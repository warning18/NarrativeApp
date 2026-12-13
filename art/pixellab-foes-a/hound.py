import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
init=Image.open('assets/visuals/fighters/plague_hound_idle_west.png').convert('RGBA')
d="a void hound seen from the side facing left, a lean hound made of black smoke and violet shadow with a faint trailing wisp of smoke, bared white teeth, pale glowing eyes, no fur, pixel art, dark fantasy, transparent background"
r=A.call('create_image_pixflux',{"description":d,"width":60,"height":60,"no_background":True,"init_image_base64":b64(init),"init_image_strength":int(sys.argv[1]) if len(sys.argv)>1 else 120,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":int(sys.argv[2]) if len(sys.argv)>2 else 3})
jf='art/pixellab-foes-a/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault('void_hound',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print([l for l in r.split('\n') if 'cost' in l or 'rror' in l])
