"""Legendary and epic redraws, 1 gen per call: python3 genG.py <legendary|epic> <seed> <strength>"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
BASE="large 16-bit pixel art of ONE flat rectangular medieval illuminated manuscript trading card seen straight from the front, filling the whole image, tall portrait, NOT a scene, no perspective, pale vellum page with a calm plain empty middle, hand-drawn, clear light from the top left, three to four tones per material, clean dark outlines, no noise, matte, not shiny, no text, no letters, no symbol, "
D={'legendary':"a wide gold-leaf painted frame all round, gold flourishes and gilded knotwork along the whole border on all four sides, NO inner stripe, gold and ochre only, and a medieval gold crown with five points topped with small gold balls and red gems seated in the top edge of the frame, the crown rising above the frame",
'epic':"a deep violet painted frame, and ONE continuous violet vine with curling tendrils growing from the top corner all the way down each side to the bottom corner, unbroken, plum and violet ink, no gold"}
src={'legendary':'art/handoff/card-manuscript/card_rare_216x400_v2.png','epic':'art/handoff/card-manuscript/card_epic_216x400_v2.png'}[k]
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
im=base64.b64encode(open(src,'rb').read()).decode()
r=A.call('create_image_pixflux',{"description":BASE+D[k],"init_image_base64":im,"init_image_strength":st,"width":216,"height":400,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"detailed shading","detail":"highly detailed","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault('G_'+k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=216,h=400,strength=st));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
