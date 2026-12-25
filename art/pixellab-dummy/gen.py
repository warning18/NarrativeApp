"""Straw practice dummy, front view, 48x48, 1 gen per call. python3 gen.py <A|B|C> <seed>"""
import sys,json,os,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed=sys.argv[1],int(sys.argv[2])
BASE="chunky 16-bit pixel art game enemy sprite, seen from the front, centred, one still frame, thick dark outline, chibi proportions with a big round head, a straw-stuffed training dummy on a wooden post, round sackcloth head with no face, straw sticking out at the neck and wrists, a few sword cuts, stands on its own wide wooden foot, not a creature, nothing alive, no glow, no eyes, "
V={'G':"a wide chunky stuffed body of rope-tied straw, yellow straw clearly visible bursting out at the neck, at both arm ends and at the waist, a round burlap sack head, the arms are one straight horizontal wooden pole across the shoulders, a thick wooden post planted in a small cross of wooden planks on the ground, a few sword cuts, no metal, no armour, muted browns and tan, straw yellow",
'F':"a big chunky burlap sack head tied with rope at the neck, a thick stuffed straw body in a rough sackcloth tunic wrapped with rope, an old dented iron breastplate strapped on, wide horizontal wooden crossbar arms with straw bursting from the ends, a few sword cuts, a wide round wooden base, it fills the whole picture, dark muted browns tans and iron greys",
'D':"a grey-beige burlap sack head tied with rope at the neck, a plain vertical wooden post for the body wrapped with straw and rope, a horizontal wooden crossbar for arms with straw poking out of the ends, a worn leather strap across the post, sword cuts in the wood and sack, a round wooden base, muted browns and greys",
'E':"a burlap sack head tied with rope at the neck, a plain vertical wooden post body with an old dented iron breastplate nailed on it, a horizontal wooden crossbar with straw poking out of its ends, sword cuts, a round wooden base, muted browns and greys",
'A':"wooden crossbar arms, a worn leather strap across the chest, ",
'B':"wooden crossbar arms, an old dented iron breastplate on its chest, ",
'C':"short stubby wooden arms, a leather strap across the chest and a small dented shoulder plate, "}[k]
BASE2="chunky 16-bit pixel art game prop sprite, seen from the front, centred, one still frame, thick dark outline, a straw training dummy for sword practice, not a creature, nothing alive, no face, no eyes, no glow, "
if k in 'DEFG': BASE=BASE2
import io
INIT=os.environ.get('INIT'); STR=int(os.environ.get('STR','80'))
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
extra={}
if INIT: extra={'init_image_base64':base64.b64encode(open(INIT,'rb').read()).decode(),'init_image_strength':STR}
r=A.call('create_image_pixflux',{**extra,"description":BASE+V,"width":48,"height":48,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-dummy/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
