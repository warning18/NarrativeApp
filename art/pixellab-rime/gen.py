"""Rime passive icons: 32x32 glyphs (pixflux, Apollo, 1 gen a try). python3 art/pixellab-rime/gen.py <key> [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
T="a single bold chunky pixel art game icon, one simple thick solid shape filling the picture, a very simple silhouette that reads at 16 pixels, pale ice blue and white with a dark navy outline, flat, transparent background, no text, "
P={'brittle':T+"an angular faceted vertical ice crystal with sharp pointed edges and one bright white zigzag crack down the middle, hard geometric facets",
'rime_bite':T+"a long sharp curved white fang pointing downward with a needle tip, bone-white with pale blue frost on the base, hard pointed shape",
'glass_shards':T+"three sharp triangular glass shards in a starburst, hard angular straight edges, bright white highlight on each, pointed tips",
'rime_bite2':T+"a big bold curved white fang tooth with very thick shapes and a thick dark outline, three blue frost drips on it, huge simple silhouette filling the picture",
'absolute_zero2':T+"a bold thick six-armed snowflake with very thick white arms and a thick dark navy outline, no circle, huge simple symmetric shape filling the picture",
'absolute_zero':T+"a thick six-pointed snowflake inside a thick circle, perfectly symmetric"}
k=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 17
r=A.call('create_image_pixflux',{"description":P[k],"width":32,"height":32,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"flat shading","detail":"low detail","seed":seed})
jf='art/pixellab-rime/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
