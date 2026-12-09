"""Hooded Stranger's stall: 5 ware pictures 32x32, Apollo palette forced, hard alpha. python3 art/pixellab-ware/gen.py <key> <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
S="pixel art game item icon, dark fantasy, a little uncanny, bold dark outline, centred, no text, no letters, "
D={'rare':S+"a single playing-card-like rule card lying face up with a thin gold edge and a dark face with one pale rune, slightly tilted",
'sealed':S+"a small dark cloth bundle tied with cord and closed with a red wax seal, a piece of gear shape bulging inside",
'charm':S+"a hanging charm: a looped thin cord, one round clear glass bead with a small white cloud inside it, and a long grey feather tied below the bead, hanging down",
'map':S+"a torn scrap of old yellowed parchment map with faint lines and a red X mark, ragged edges",
'blood':S+"a single bright red drop of blood falling onto an old dark coin"}
k,seed=sys.argv[1],int(sys.argv[2])
r=A.call('create_image_pixflux',{"description":D[k],"width":32,"height":32,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-ware/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,[l for l in r.split('\n') if 'cost' in l])
