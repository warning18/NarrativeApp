"""Tower market floor plate: pixen 180x320 (the peaceful-plates recipe), then snapped to Apollo greys. 1 gen each try. python3 art/pixellab-market/gen.py <seed>"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
seed=int(sys.argv[1])
d="pixel art, inside a tall round stone tower stairwell, a wide stone landing with several lit hanging lanterns along the curved wall and a warm lantern glow on dark teal-grey stone blocks, a stair far up in the background only, muted palette, flat colour with a dark ink outline, light from the top-left, the bottom third of the picture is a wide empty flat paved stone floor seen from the front with nothing on it, no stairs and no awning and no furniture near the floor, calm, no stalls, no tables, no goods, no characters, no text, no glow"
r=A.call('create_image_pixen',{"description":d,"width":180,"height":320,"seed":seed})
jf='art/pixellab-market/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault('plate',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print([l for l in r.split('\n') if 'cost' in l])
