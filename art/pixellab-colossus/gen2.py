"""Colossus v2 (realistic), 180x320 create_image_pixen, 1 gen each. python3 art/pixellab-colossus/gen2.py <tower|descent|hero> <seed>"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
S="realistic dark pixel art, forms carved by one strong light from the top left and big dark masses, limited palette, clean pixel clusters, no smooth gradient, no blur, no cartoon, no chibi, no thick outline, edges lost in mist and dust, seen from the ground far below with strong foreshortening, portrait scene, the bottom fifth is calm and dark, no text, no characters, no UI"
D={'tower':"a colossal ancient ruined giant of black, ash grey and muted violet weathered stone and worn old plate, small head for the huge body, a solemn weathered human face high above, partly hazy, with two pale cold lights for eyes, a crown like a broken ring of ruined tower spires, shoulders and arm like cracked cliff with old plate worn into the stone, no trim, no jewels, the enormous arm comes down across the picture and dissolves into rolling waves of grey ash that pour down to the ground, the near fist huge, dark void sky, one cold light, "+S,
'descent':"a colossal ancient eroded stone titan statue of grey stone and dull green moss, small calm weathered face with cheeks and nose worn by time high above, partly hazy, a thin ring of roots and broken stone behind the head, stone skin cracked like rock with roots and moss growing in the seams, a little old gold light in the cracks, bent forward, one huge weathered stone hand with real knuckles, nails and creases reaching over the viewer in the foreground, clouds around the arms, a drowned forest and tiny ruins far below, "+S}
k,seed=sys.argv[1],int(sys.argv[2])
if k=='hero':
    r=A.call('create_image_pixflux',{"description":"tiny realistic pixel art figure seen from behind, a traveller in a long hooded cloak, natural proportions, standing, dark muted browns, light from the top left, small dark outline only, no weapon","width":40,"height":40,"no_background":True,"view":"low top-down","direction":"north","seed":seed})
else:
    r=A.call('create_image_pixen',{"description":D[k],"width":180,"height":320,"no_background":False,"view":"side","outline":"selective outline","detail":"high detail","seed":seed})
jf='art/pixellab-colossus/jobs2.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(k,seed,r[:300] if not A.field(r,'job_id') else [l for l in r.split('\n') if 'cost' in l or 'rror' in l or 'job' in l])
