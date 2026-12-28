"""Whole card fronts in four styles, 1 gen per call: python3 genJ.py <ink|wave|tonga|india> <seed> [init_file strength]"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
st_,seed=sys.argv[1],int(sys.argv[2])
BASE="16-bit pixel art, blank trading card template, front view, flat, tall portrait, filling the whole image, a THICK closed border all round, 18 pixels wide, much thicker than a line, with rounded corners and a dark outer edge, a large empty picture window with a thin inner frame in the upper half, a narrow empty name banner under it, and a large empty plain pale vellum text panel below, all three areas completely empty and flat, matte, not shiny, no text, no letters, no symbols, no figures, no scene, "
S2={'wave':"a rectangular picture FRAME seen flat from the front, Hokusai woodblock print style: the frame is a band exactly 18 pixels wide of rolling deep Prussian blue waves with white foam tips repeating along all four sides, the band has the same width everywhere and a dark outer edge, ONE even deep Prussian blue border, exactly the same thickness on all four sides, made of stylised wave lines and foam only inside the thickness of the border, a big wave crest curling in each of the two bottom corners, small cloud lines along the top border, flat blue tones, clear black outline, no scroll, no ribbon, no banner, nothing inside",
'ink':"Japanese sumi-e style: the border is made of FOUR separate thick black ink brush strokes, one along each side, overlapping at the corners, each stroke thick in the middle and ending in a dry-brush tail, rough brush texture, one small red seal stamp in a lower corner, nothing inside"}
S={'ink':"Japanese sumi-e ink style: the border is a black dry brush-stroke ink frame with uneven brush edges, the banner is a black ink stroke, one small red seal stamp in a lower corner, vellum and black ink with a little grey wash",
'wave':"Hokusai woodblock print style: the border is deep Prussian blue with wave crests and foam lines running round the whole frame, flat blue tones, clear black outline, the banner a blue wave band",
'tonga':"Tongan bark cloth ngatu style: the border is made of brown and black bark cloth bands with large bold triangles and bars running round the whole frame, uneven dye, the banner a brown band of triangles",
'india':"Indian hand block print style: the border is a block-print frame of lotus flowers and leaves alternating all round in indigo blue and madder red, slightly uneven ink, the banner a red and indigo lotus band"}
STRUCT="the card has THREE clearly separate framed areas inside the thick border: a tall framed picture window in the upper half with its own thin dark frame line, directly under it a narrow name banner with its own dark outline, and below that a large framed text panel with its own dark outline, "
BASE=BASE.replace('a large empty picture window with a thin inner frame in the upper half, a narrow empty name banner under it, and a large empty plain pale vellum text panel below, all three areas completely empty and flat,','the whole inside is ONE large empty plain pale vellum field,')
import os
S=dict(S,**S2) if os.environ.get('V2') else S
p={"description":BASE+S[st_],"width":216,"height":400,"no_background":True,"color_image_base64":base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode(),"outline":"single color black outline","shading":"flat shading","detail":"highly detailed","seed":seed}
if len(sys.argv)>4: p["init_image_base64"]=base64.b64encode(open(sys.argv[3],'rb').read()).decode(); p["init_image_strength"]=int(sys.argv[4])
r=A.call('create_image_pixflux',p)
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault('J_'+st_,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=216,h=400,init=sys.argv[3] if len(sys.argv)>4 else None));json.dump(J,open(jf,'w'));print(st_,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
