"""Die-face tile sample: one 128x128 tile per style A-D (pixflux, Apollo forced), neutral edge. python3 art/pixellab-diefaces/gen.py <style> <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
C="a single square die-face tile seen straight on from the front, filling the whole picture edge to edge, a plain empty calm flat central area where a symbol will be placed, a neutral edge in the same material, no colours on the edge, no symbol, no numbers, no text, pixel art, dark fantasy, "
D={'A':C+"inked parchment paper with a stitched dotted border just inside the edge, warm cream paper, faint ink stains, hand-inked",
'B':C+"carved dark Tower stone, grey-teal chiselled stone with an inset bevelled square panel and chipped edges",
'C':C+"dark lacquered wood planks with visible grain and dark brown tones, and small dull brass corner plates",
'D':C+"engraved bone ivory, cream and pale grey bone with a thin engraved line border and fine hairline cracks"}
k,seed=sys.argv[1],int(sys.argv[2])
r=A.call('create_image_pixflux',{"description":D[k],"width":128,"height":128,"no_background":False,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-diefaces/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
