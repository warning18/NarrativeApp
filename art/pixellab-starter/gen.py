"""Starter icons for 3 callings: 32x32 glyphs (pixflux, Apollo, 1 gen a try). python3 art/pixellab-starter/gen.py <key[:seed]> ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
T="a single bold chunky pixel art game icon, one simple thick solid shape filling the picture, a very simple silhouette that reads at 16 pixels, bright cream white with one strong accent colour and a dark outline, flat, transparent background, no text, "
P={'quick_hands':T+"a solid filled bright cream white open hand seen from the front, five thick separated fingers spread wide, with three orange speed lines on its side, filled not outlined",
'twist_the_knife':T+"a dagger stabbed point-down into the ground with a thick curved arrow twisting around the blade",
'low_blow':T+"a clenched fist seen from the front with four visible finger knuckles, and a thick arrow pointing down beneath it",
'ember_ward':T+"a round shield with one glowing orange ember flame in its centre",
'bank_the_coals':T+"a small heap of glowing red-orange coals in an iron bowl with a little flame",
'sanctuary':T+"a small stone chapel arch doorway with a warm glowing light inside and a ring of light above",
'steady_breath':T+"a pair of lungs with a windpipe, pale pink, with a thick curl of air beside them",
'twist_a':T+"a large thick dagger pointing straight down, a bold circular arrow ring around its blade showing a twist, the ring as wide as the dagger is long",
'twist_b':T+"a dagger seen from above pointing at the viewer's left, with a thick spiral swirl of three loops winding around the blade",
'twist_c':T+"a bold dagger with a wide blade and a big curved double arrow wrapped around it like a screw turn, very thick lines, filling the picture",
'lb_a':T+"a leather boot kicking sideways into a knee, seen from the side, a thick red arrow pointing down beside it",
'lb_b':T+"a clenched fist seen from the side punching downward with a thick red arrow pointing down and small impact marks, solid filled",
'hb_a':T+"a single leather boot seen from the side with a long arrow stuck through it from side to side, fletching on one end",
'hb_b':T+"a bare foot and ankle seen from the side with a thick iron shackle and a short chain on the ankle, solid filled",
'hobble':T+"a leg with a thick rope snare loop tied around the ankle, tight",
'patience':T+"an hourglass with sand running through, thick shapes"}
jf='art/pixellab-starter/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[1:]:
    k,_,sd=arg.partition(':');seed=int(sd) if sd else 17
    r=A.call('create_image_pixflux',{"description":P[k],"width":32,"height":32,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"flat shading","detail":"low detail","seed":seed})
    J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
