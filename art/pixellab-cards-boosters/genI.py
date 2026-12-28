"""ONE ornament alone, no init image, 1 gen per call: python3 genI.py <wave|tonga|india|ink> <seed>"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed=sys.argv[1],int(sys.argv[2])
S={'wave':("16-bit pixel art, ONE wide horizontal strip: a single great curling wave with claw-like foam fingers and a small cloud line above it, Hokusai woodblock print style, flat Prussian blue tones, a clear black outline, plain transparent background, nothing else, no text",216,96),
'tonga':("16-bit pixel art, ONE wide horizontal strip of Tongan ngatu bark cloth, pale tan cloth hand-painted in dark brown and black with a row of BIG bold black triangles pointing up and down, thick black bars above and below, uneven dye, a little worn, plain transparent background, nothing else, no text",216,64),
'india':("16-bit pixel art, ONE wide horizontal block-print border strip: lotus flowers and leaves alternating in a repeating rhythm, indigo blue and madder red ink, slightly uneven ink, bold shapes, no thin dashes, plain transparent background, nothing else, no text",216,64),
'ink':("16-bit pixel art, ONE big sumi-e black ink calligraphy brush stroke forming a loose rope knot: a thick bold brush loop crossing over itself like a knot, then a tail that thins out into a dry-brush end, wide thick brush strokes, black ink only on a plain transparent background, nothing else, no frame, no text",128,128)}
d,w,h=S[k]
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":d,"width":w,"height":h,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"flat shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault('I_'+k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=w,h=h));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
