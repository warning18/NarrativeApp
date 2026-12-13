"""Tier A foe stills by img2img from a live sprite's pose (pixflux 48x48, 1 gen). python3 art/pixellab-foes-a/still.py <foe> [strength] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
S="seen from the side facing left, chibi dark fantasy pixel art, one pixel dark outline, transparent background, "
P={'catacomb_ghoul':('sedge_returned',S+"a hunched emaciated ghoul, grey-green sunken skin, long thin arms with clawed hands, ragged brown pilgrim rags and a torn hood, hungry open mouth, pale dead eyes"),
'bone_sexton':('inquisition_warden',S+"an undead sexton, a tall gaunt skeleton in a dusty black cassock, a bare bone-white skull face with empty eye sockets and no hood, bony hands, holding a long wooden spade over the shoulder, a ring of keys at the belt"),
'drowned_pilgrim':('inquisition_penitent',S+"a drowned pilgrim, a corpse in sodden dark teal-blue robes soaked and dripping with black water, green seaweed hanging from a ragged hood, bloated pale blue-grey skin, hollow white eyes, a long rope-bound wooden staff"),
'hollow_reflection':('sedge_returned',S+"a hollow mirror double of an adventurer, the whole body pale silver-grey like cracked glass, a blank smooth empty face with no features, a plain grey tunic and short cloak, thin white cracks across the body, shimmering edges")}
k=sys.argv[1];src,desc=P[k]
init=Image.open(f'assets/visuals/fighters/{src}_idle_west.png').convert('RGBA');w,h=init.size
r=A.call('create_image_pixflux',{"description":desc,"width":w,"height":h,"no_background":True,"init_image_base64":b64(init),"init_image_strength":int(sys.argv[2]) if len(sys.argv)>2 else 90,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":int(sys.argv[3]) if len(sys.argv)>3 else 5})
jf='art/pixellab-foes-a/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k+'_s',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,w,h,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
