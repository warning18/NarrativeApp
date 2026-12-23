"""Tower foes redrawn in the live foes' own style: a pixflux re-skin of a live foe's south sprite (Apollo palette forced, 1 gen), then (sexton) a v3 character from it as reference (1 gen). python3 art/pixellab-foes-redo/gen.py <sexton|hound> <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
W={'sexton':('art/proposals/foes-south/inquisition_warden_south.png',48,"pixel art game sprite, an undead sexton seen from the front, a skeleton with a bone-white skull face and empty black eye sockets wearing a dusty black hooded cassock, holding a long wooden spade upright in one hand, a few flat tones, thick black outline, small chibi body and large head"),
'hound':('assets/visuals/boss_south/plague_hound.png',60,"pixel art game sprite, a void hound seen from the front on four legs, a lean four-legged dog made entirely of dark blue-grey smoke, no fur, no brown, no red, with a pale grey smoky mane, glowing pale eyes and white teeth, wisps of smoke curling off its back, a few flat tones, thick black outline")}
k=sys.argv[1];seed=int(sys.argv[2]);st=int(sys.argv[3]);src,sz,desc=W[k]
init=Image.open(src).convert('RGBA')
r=A.call('create_image_pixflux',{"description":desc,"width":sz,"height":sz,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"flat shading","detail":"low detail","view":"low top-down","direction":"south","seed":seed})
jf='art/pixellab-foes-redo/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else []
J.append({'k':k,'seed':seed,'st':st,'job':A.field(r,'job_id')});json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
