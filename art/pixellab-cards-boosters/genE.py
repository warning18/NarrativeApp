"""Four card directions at 216x400, 1 gen per call: python3 genE.py <A|B|C|D> <seed>"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed=sys.argv[1],int(sys.argv[2]); W,Hh=216,400
STYLE="large 16-bit pixel art of ONE flat rectangular medieval trading card object seen straight from the front, filling the whole image edge to edge, tall portrait, NOT a scene, no room, no floor, no arch, no doorway, no background, no perspective, hand-drawn pixel art, clear light from the top left, three to four tones per material, clean dark outlines, no noise, matte, not shiny, no text, no letters, no symbol, a very large plain recessed picture window filling the upper two thirds, left empty and flat, and below it a calm flat plain zone left empty, "
D={'A':"a carved dark oak plank card with chamfered carved edges, black iron straps, iron corner fittings and iron nails, wood grain, a large rectangular picture window set into the plank with a thin iron rim",
'B':"an illuminated manuscript page on pale vellum, the picture window framed in a painted border of red and blue and ochre interlace with small vines and corner flourishes, ink outlines, the plain zone is bare vellum",
'C2':"a heraldic tapestry card in plain deep red wool, flat and clean with soft cloth folds only, a straight cream stitched hem line all round, a woven dark gold braid along the top edge, full card height, no pattern, no smudge, no noise, no green, the picture window is a large rectangular area sewn on with cream stitches",
'C':"a heraldic woven cloth card in dull deep green wool, rectangular with a straight bottom edge, with a stitched cream hem, a woven braid border, a small wooden rod across the top, the picture window sewn on with cream stitches",
'D':"a chiselled grey limestone slab card with a flat carved bevelled border, small iron clamps at the corners, a few moss patches and worn chips, the picture window is a large rectangular recessed panel, the plain zone is a smooth flat stone"}
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":STYLE+D[k],"width":W,"height":Hh,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"detailed shading","detail":"highly detailed","seed":seed})
SEEDN=int(sys.argv[3]) if len(sys.argv)>3 else 0
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault('E_'+k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=W,h=Hh));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l or 'size' in l.lower()])
