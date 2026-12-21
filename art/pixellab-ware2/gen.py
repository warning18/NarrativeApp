"""Tower store ware icons 32x32 (pixflux, Apollo forced, 1 gen a try). python3 art/pixellab-ware2/gen.py <key[:seed]> ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
T="a single pixel art game item icon, dark fantasy, painted object, centred and filling the picture, clear silhouette that reads at 32 pixels on a dark background, one pixel dark outline, transparent background, no text, "
P={'skill_fuse':T+"a thick diagonal braid made of one dark ink rope and one red ink rope twisted together, filling the picture, a bright cream quill nib with a split tip at the lower end",
'skill_rank':T+"a small old parchment page with a bold rank chevron (a stack of V stripes) half inked in wet dark red ink, a quill nib at the end of the stroke",
'skill_fresh':T+"an old parchment page, the top line of writing struck through by one thick bold red horizontal stroke, and three clean fresh lines of dark writing below it",
'dice_cut':T+"a cream bone six-sided die seen at an angle with two madder red thread knots tied on it, loose thread ends",
'relic_light':T+"a guttering candle stub with one last small flame and pooled wax around its base, a dark brass dish"}
jf='art/pixellab-ware2/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[1:]:
    k,_,sd=arg.partition(':');seed=int(sd) if sd else 17
    r=A.call('create_image_pixflux',{"description":P[k],"width":32,"height":32,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
    J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
