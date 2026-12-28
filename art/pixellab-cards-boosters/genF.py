"""Manuscript card rarities from direction B, 1 gen per call: python3 genF.py <rare|epic|legendary> <seed> <strength>"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
BASE="large 16-bit pixel art of ONE flat rectangular medieval illuminated manuscript trading card seen straight from the front, filling the whole image edge to edge, tall portrait, NOT a scene, no perspective, pale vellum page with a calm plain empty middle, a thin outer frame, hand-drawn, clear light from the top left, three to four tones per material, clean dark outlines, no noise, matte, not shiny, no text, no letters, no symbol, "
D={'common':"the painted border is plain OCHRE and brown with simple small corner pieces and a few simple swirls only at the corners, humble and sparse, ochre and red-brown ink",
'rare':"the painted border is BLUE interlace and knotwork with ochre corner pieces, richer than a plain border, swirls only at the corners and the sides, deep blue and steel blue ink",
'epic':"the painted border is DEEP VIOLET interlace, fuller and denser knotwork with vines and flourishes along all four sides and bold corner pieces, violet and plum with a little ochre",
'legendary':"the painted border is rich GOLD LEAF with full flourishes, dense gilded knotwork on all four sides, gold corner pieces, and a small gold crown at the top centre of the frame, gold and ochre with red accents"}
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
im=base64.b64encode(open('art/pixellab-cards-boosters/rawC/E_B_0_s1.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":BASE+D[k],"init_image_base64":im,"init_image_strength":st,"width":216,"height":400,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"detailed shading","detail":"highly detailed","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault('F_'+k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=216,h=400,strength=st));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
