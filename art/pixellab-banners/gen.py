"""Foe family banners: 64x96 stills, pixflux, Apollo palette forced, hard alpha. 1 gen each. python3 art/pixellab-banners/gen.py <family|all> <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
R="pixel art, a classic rectangular hanging cloth banner on a wooden crossbar with two hanging cords, straight sides and a swallowtail bottom edge, seen from the front, dark fantasy, bold dark outline, a plain empty flat middle field with no emblem in the centre, no text, "
F="pixel art, a classic flag on a tall wooden pole, a rectangular cloth flag waving to the right, seen from the front, dark fantasy, bold dark outline, a plain empty flat middle field with no emblem in the centre, no text, "
D={
'beast':R+"tan animal-hide cloth with stitched seams, a small claw-mark sign at the top edge",
'undead':R+"grey tattered shroud cloth, a small white skull sign at the top edge",
'outlaw':F+"ragged torn red cloth with frayed edges, a dark patch stitched in the corner",
'warden':R+"plain steel grey cloth, a clear gold cross sign near the top of the cloth, a gold trim",
'cultist':F+"deep purple cloth, a small gold crescent moon sign at the top corner, gold trim",
'construct':R+"uniform dark iron grey cloth, the same grey everywhere, with a row of round metal rivets along each side edge",
'giant':R+"thick rough warm brown animal hide, a lighter brown tone, crude heavy stitching, huge and heavy",
'void':R+"black cloth with a purple sheen, thin magenta glowing edge lines",
'angel':R+"white cloth with gold trim and a gold border, pure and clean, a soft halo of light at the top",
'demon':R+"bright deep crimson red cloth, strongly red, with dark scorched edges only at the bottom, jagged flame-shaped bottom edge"}
fam=sys.argv[1];seed=int(sys.argv[2]);keys=list(D) if fam=='all' else [fam]
jf='art/pixellab-banners/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for k in keys:
    r=A.call('create_image_pixflux',{"description":D[k],"width":64,"height":96,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
    J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,[l for l in r.split('\n') if 'cost' in l],flush=True)
