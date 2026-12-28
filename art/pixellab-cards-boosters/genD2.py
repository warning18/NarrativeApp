"""Large parchment card from a layout skeleton, 1 gen: python3 genD2.py <seed> <strength>"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
seed,st=int(sys.argv[1]),int(sys.argv[2])
d="large 16-bit pixel art of ONE blank medieval trading card seen straight from the front, filling the whole image, an illuminated cream parchment page set in a thin carved dark wood frame with carved corner blocks, small iron nails and a faint wood grain, a plain flat warm tan leather picture window with a thin dark border, a slim dark name band, a light parchment text panel with a thin border, hand-drawn, clear light from the top left, three to four tones per material, clean dark outlines, no noise, no text, no symbol, matte, not shiny"
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
im=base64.b64encode(open('art/pixellab-cards-boosters/skelC/parchment_large.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":d,"init_image_base64":im,"init_image_strength":st,"width":208,"height":344,"no_background":False,"color_image_base64":pal,"outline":"single color black outline","shading":"detailed shading","detail":"highly detailed","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault('D_parchment_skel',[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=208,h=344,strength=st));json.dump(J,open(jf,'w'));print(seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
