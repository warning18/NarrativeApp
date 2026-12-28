"""Brush marks alone on a plain background, no init, 1 gen per call: python3 genK.py <key> <seed> [w h]"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed=sys.argv[1],int(sys.argv[2]); w=int(sys.argv[3]) if len(sys.argv)>3 else 256; h=int(sys.argv[4]) if len(sys.argv)>4 else 256
S={'g_ink':"16-bit pixel art, ONE single large open circle painted with one bold brush stroke, thick and solid at the start and thinning into dry-brush streaks at the end, an enso, black sumi ink only, plus one tiny red dab beside it, a lot of empty space, plain flat background, nothing else, no text, no frame",
'g_wave':"16-bit pixel art, ONE single great sweeping arc painted with one broad bold Prussian blue brush stroke, solid and thick then thinning, breaking at its end into three or four small white and pale blue foam flecks, abstract not a literal wave, flat tones, plain flat background, nothing else, no text, no frame",
'g_tonga':"16-bit pixel art, TWO or THREE large abstract angular planes of flat earth brown and black paint, bold geometric shapes with hand-dabbed uneven edges, overlapping, like torn bark cloth, only brown and black, plain flat background, nothing else, no text, no frame",
'g_india':"16-bit pixel art, ONE huge half flower seen as a few broad petal brush strokes fanning out from the lower left, deep indigo blue petals and ONE single madder red petal, bold solid strokes with dry streaks at the tips, abstract, plain flat background, nothing else, no text, no frame",
'strokes':"16-bit pixel art, a sheet of FOUR separate long horizontal dry brush strokes stacked one above the other with space between them, black sumi ink, each stroke thick in the middle and thin at the ends, rough ragged dry-brush ends with bristle streaks, a few small drips and splashes beside them, painted by hand, plain flat background, nothing else, no text",
'corner':"16-bit pixel art, TWO separate single wide black ink brush strokes each turning a right-angle corner like an L, thick then thin with dry-brush streaks and ragged ends, a few drips, painted by hand, plain flat background, nothing else, no text",
'wash':"16-bit pixel art, FOUR separate loose pale watercolour wash patches each with rough uneven edges and soft darker rims, one single flat colour, painted by hand, plain flat background, nothing else, no text",
'wash2':"16-bit pixel art, ONE big loose rectangular watercolour wash stain, soft pale colour fading to uneven ragged edges with a few runs and darker rim marks, brush marks visible, painted by hand, plain flat background, nothing else, no text",
'wave':"16-bit pixel art, ONE wide Prussian blue brush stroke that sweeps along and curls up into a wave crest with a few white foam dabs, loaded brush, dry streaks, rough ends, painted by hand, plain flat background, nothing else, no text",
'tonga':"16-bit pixel art, a row of hand-dabbed triangles in brown and black earth paint on pale bark cloth, uneven, painted by hand with a brush, plain flat background, nothing else, no text",
'india':"16-bit pixel art, a few lotus petals and leaves each made of single brush dabs, indigo blue and madder red paint, loaded brush, uneven, painted by hand, plain flat background, nothing else, no text"}
A_="16-bit pixel art, ONE single abstract gesture, plain flat background, nothing else, no text, no frame, "
S['i_split']=A_+"one vertical falling black sumi ink brush stroke from the top that splits into two dry branches at its end, thick then thin, dry-brush streaks, loaded brush"
S['i_split2']=A_+"one THICK bold black sumi ink brush stroke falling from the top of the image, wide at the top, that forks near the middle into two thick branches, one going left and one going right, each ending in dry-brush streaks, calligraphic, loaded brush"
S['i_cross2']=A_+"two thick calligraphic black sumi ink brush strokes of different thickness crossing at a shallow angle like a loose X, one long and one shorter, rough dry-brush ends, loaded brush"
S['i_cross']=A_+"two thick black sumi ink brush strokes crossing each other like an X, bold, dry-brush ragged ends"
S['i_sweep']=A_+"one wide horizontal black sumi ink brush sweep that fades into dry streaks at its right end, bold and thick at the left"
S['i_drop']=A_+"one big black sumi ink drop with splashes and droplets bursting around it, radiating, bold"
S['w_curl']=A_+"one rising curl painted with a broad Prussian blue brush stroke, solid then thinning, flat blue tones only, abstract"
S['w_currents']=A_+"three thin parallel flowing currents painted with Prussian blue brush strokes, long curved lines, flat blue tones, abstract"
S['w_moon']=A_+"one big round swell like a moon painted as a flat Prussian blue disc rising over a single thin blue horizontal line, abstract, flat tones"
S['w_spray2']=A_+"falling spray: about fifteen separate short Prussian blue brush strokes and round dabs of different sizes scattered and falling diagonally from the top right to the bottom left like sea spray, lots of empty space between them, flat blue tones"
S['i_cross3']=A_+"two HUGE thick calligraphic black sumi ink brush strokes crossing like a loose X, each stroke running corner to corner and filling the whole image edge to edge, rough dry-brush ends, loaded brush"
S['i_sweep2']=A_+"one very wide thick black sumi ink horizontal brush sweep about one third of the image tall, solid black at the left, the right end breaking into wild long dry bristle streaks and splatters, loaded brush, bold"
S['w_currents2']=A_+"three long thin parallel flowing currents painted with Prussian blue brush strokes, each stroke curving across the whole image from edge to edge, big sweeping lines filling the image, flat blue tones"
S['w_moon2']=A_+"one HUGE flat Prussian blue disc like a moon filling most of the image, cut by a single thin pale blue horizontal line through its lower part, flat tones, abstract"
S['w_spray']=A_+"falling spray painted as many blue and pale blue brush dabs and short strokes falling downward from the top, Prussian blue, abstract"
S['t_tri']=A_+"two large facing flat triangles, one earth brown one black, flat color planes with slightly dabbed hand-painted edges, NO shading, NO 3D, torn paper cut look"
S['t_step']=A_+"a stepped diagonal flat plane in earth brown and black, a staircase shape running corner to corner, flat color, NO shading, NO 3D, dabbed hand-painted edges"
S['t_band']=A_+"a broad flat earth brown band crossing diagonally cut by a black wedge, flat color planes, NO shading, NO 3D, dabbed hand-painted edges"
S['t_bars']=A_+"three stacked flat horizontal bars of different lengths, earth brown and black, flat color, NO shading, NO 3D, uneven dabbed hand-painted edges"
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":S[k],"width":w,"height":h,"no_background":True,"color_image_base64":pal,"outline":"lineless","shading":"flat shading","detail":"medium detail","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault('K_'+k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=w,h=h));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
