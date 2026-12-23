"""Tower foes redrawn in the live foes' own style: a pixflux re-skin of a live foe's south sprite (Apollo palette forced, 1 gen), then (sexton) a v3 character from it as reference (1 gen). python3 art/pixellab-foes-redo/gen.py <sexton|hound> <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
W={
'ghoul':('art/proposals/foes-south/street_bandit_south.png',48,"pixel art game sprite, a catacomb ghoul seen from the front, a hunched emaciated corpse-eater with grey-green sunken skin and a bare hungry face with dark eye sockets, very long thin arms hanging down to its knees with clawed hands, a ragged brown hooded cloak, a few flat tones, thick black outline, small chibi body and large head"),
'pilgrim':('art/proposals/foes-south/inquisition_auxiliary_south.png',48,"pixel art game sprite, a drowned pilgrim seen from the front, a sodden blue-grey hooded robe, pale waterlogged skin, green algae and seaweed hanging from the hood and shoulders, holding a long wooden staff with a small lit lantern on top, a few flat tones, thick black outline, small chibi body and large head"),
'reflection':('art/proposals/foes-south/white_soldier_south.png',48,"pixel art game sprite, a hollow reflection seen from the front, a figure in a plain grey hooded cloak with a smooth blank polished silver mirror face and no features, pale silver and grey only, a few flat tones, thick black outline, small chibi body and large head"),
'knight':('art/proposals/foes-south/wreck_scavenger_south.png',48,"pixel art game sprite, an unmade knight seen from the front, an empty suit of dark steel plate armour with a closed black visor, a tattered dark purple cape, a long sword held down in front, violet glow in the gaps of the armour, a few flat tones, thick black outline, small chibi body and large head"),
'sexton':('art/proposals/foes-south/inquisition_warden_south.png',48,"pixel art game sprite, an undead sexton seen from the front, a skeleton with a bone-white skull face and empty black eye sockets wearing a dusty black hooded cassock, holding a long wooden spade upright in one hand, a few flat tones, thick black outline, small chibi body and large head"),
'hound':('assets/visuals/boss_south/plague_hound.png',60,"pixel art game sprite, a void hound seen from the front on four legs, a lean four-legged dog made entirely of dark blue-grey smoke, no fur, no brown, no red, with a pale grey smoky mane, glowing pale eyes and white teeth, wisps of smoke curling off its back, a few flat tones, thick black outline")}
k=sys.argv[1];seed=int(sys.argv[2]);st=int(sys.argv[3]);src,sz,desc=W[k]
init=Image.open(src).convert('RGBA')
r=A.call('create_image_pixflux',{"description":desc,"width":sz,"height":sz,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"flat shading","detail":"low detail","view":"low top-down","direction":"south","seed":seed})
jf='art/pixellab-foes-redo/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else []
J.append({'k':k,'seed':seed,'st':st,'job':A.field(r,'job_id')});json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
