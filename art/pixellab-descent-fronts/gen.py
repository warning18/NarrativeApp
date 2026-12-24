"""Head-on versions of three Descent animals. python3 gen.py <jaguar|caiman|leafcutters> <seed> <strength>"""
import sys,json,os,base64,io
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
SRC=f'/tmp/mainassets/assets/visuals/descent/foes/descent_{k}_south.png'
D={'jaguar':"pixel art spotted jaguar seen from the front, head-on, crouched low and facing the viewer with the face and both front paws toward us, orange fur with black rosettes, cream chest, tail curled behind, jungle game enemy, dark outline",
'caiman':"pixel art dark green caiman crocodile seen from the front, head-on, big snout and jaws toward the viewer, two eyes on top, scaly back with ridges, front legs splayed, jungle game enemy, dark outline",
'leafcutters':"pixel art giant red-brown leafcutter ant seen from the front, head-on, facing the viewer with big mandibles, two feelers, carrying a green leaf above its head, six legs, jungle game enemy, dark outline"}[k]
im=Image.open(SRC).convert('RGBA')
def b64(i):
    b=io.BytesIO();i.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
# palette swatch from the old sprite
cols=sorted({c[:3] for c in im.getdata() if c[3]>0}); n=len(cols); sw=Image.new('RGB',(n,1))
for i,c in enumerate(cols): sw.putpixel((i,0),c)
sw=sw.resize((n*4,4),Image.NEAREST)
r=A.call('create_image_pixflux',{"description":D,"width":48,"height":48,"no_background":True,"init_image_base64":b64(im),"init_image_strength":st,"color_image_base64":b64(sw),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-descent-fronts/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,strength=st));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
