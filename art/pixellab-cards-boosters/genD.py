"""Large whole cards (208x344), 1 gen per call: python3 genD.py <parchment|leather> <tier> <seed> [initfile strength]"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,t,seed=sys.argv[1],sys.argv[2],int(sys.argv[3])
STYLE="large 16-bit pixel art of ONE blank medieval trading card seen straight from the front, filling the whole image, portrait, hand-drawn pixel art with clear light from the top left, three to four tones per material, clean dark outlines, no noise, no text, no letters, no symbol, matte, not shiny, warm, "
LAY="inside the frame, three separate rectangular areas stacked: a big rectangular picture window with a thin dark border in the upper part filled with plain flat warm tan leather, under it a slim dark brown name band, and below that a pale cream parchment text panel with a thin border, all three left plain and empty, "
M={'parchment':"an illuminated cream parchment page set in a thin carved dark wood frame with small carved corner blocks and tiny iron nails, ",
'leather':"warm mid-brown (not red) leather cover with visible cream stitches along the edge, worn light edges and highlights, small iron corner plates, a pale parchment panel sewn on the lower part, "}
T={'common':"plain and humble, a simple cord, no ornament",
'rare':"better made: blued dark-blue iron corners and a row of iron rivets",
'legendary':"richly made: carved gilded gold frame, gold corner pieces, and a small gold crown piece standing on the top edge"}
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
p={"description":STYLE+M[k]+LAY+T[t],"width":208,"height":344,"no_background":False,"color_image_base64":pal,"outline":"single color black outline","shading":"detailed shading","detail":"highly detailed","seed":seed}
if len(sys.argv)>5: p["init_image_base64"]=base64.b64encode(open(sys.argv[4],'rb').read()).decode(); p["init_image_strength"]=int(sys.argv[5])
r=A.call('create_image_pixflux',p)
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault(f'D_{k}_{t}',[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=208,h=344));json.dump(J,open(jf,'w'));print(k,t,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
