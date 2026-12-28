"""Brush marks alone on a plain background, no init, 1 gen per call: python3 genK.py <key> <seed> [w h]"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed=sys.argv[1],int(sys.argv[2]); w=int(sys.argv[3]) if len(sys.argv)>3 else 256; h=int(sys.argv[4]) if len(sys.argv)>4 else 256
S={'strokes':"16-bit pixel art, a sheet of FOUR separate long horizontal dry brush strokes stacked one above the other with space between them, black sumi ink, each stroke thick in the middle and thin at the ends, rough ragged dry-brush ends with bristle streaks, a few small drips and splashes beside them, painted by hand, plain flat background, nothing else, no text",
'corner':"16-bit pixel art, TWO separate single wide black ink brush strokes each turning a right-angle corner like an L, thick then thin with dry-brush streaks and ragged ends, a few drips, painted by hand, plain flat background, nothing else, no text",
'wash':"16-bit pixel art, FOUR separate loose pale watercolour wash patches each with rough uneven edges and soft darker rims, one single flat colour, painted by hand, plain flat background, nothing else, no text",
'wash2':"16-bit pixel art, ONE big loose rectangular watercolour wash stain, soft pale colour fading to uneven ragged edges with a few runs and darker rim marks, brush marks visible, painted by hand, plain flat background, nothing else, no text",
'wave':"16-bit pixel art, ONE wide Prussian blue brush stroke that sweeps along and curls up into a wave crest with a few white foam dabs, loaded brush, dry streaks, rough ends, painted by hand, plain flat background, nothing else, no text",
'tonga':"16-bit pixel art, a row of hand-dabbed triangles in brown and black earth paint on pale bark cloth, uneven, painted by hand with a brush, plain flat background, nothing else, no text",
'india':"16-bit pixel art, a few lotus petals and leaves each made of single brush dabs, indigo blue and madder red paint, loaded brush, uneven, painted by hand, plain flat background, nothing else, no text"}
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":S[k],"width":w,"height":h,"no_background":True,"color_image_base64":pal,"outline":"lineless","shading":"flat shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault('K_'+k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=w,h=h));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
