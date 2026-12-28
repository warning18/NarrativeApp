"""Four embellishment styles, common and legendary, 1 gen per call: python3 genH.py <ink|wave|tonga|india> <common|legendary> <seed> [strength]"""
import sys,json,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
st_,tier,seed=sys.argv[1],sys.argv[2],int(sys.argv[3]); st=int(sys.argv[4]) if len(sys.argv)>4 else 50
BASE="large 16-bit pixel art of ONE flat rectangular trading card page seen straight from the front, filling the whole image, tall portrait, NOT a scene, no perspective, pale vellum page with a LARGE calm plain empty middle, simple, few marks, black ink as the common thread, matte, not shiny, no text, no letters, no fake writing, clean dark outlines, no noise, "
S={('ink','common'):"sumi-e Japanese ink style like a haiku: almost empty page, a dry-brush black ink edge instead of a frame, ONE small black ink drop with a faint ripple near the top, one tiny red seal stamp in a corner, black ink and grey wash only, lots of empty space",
('ink','legendary'):"sumi-e Japanese ink style like a haiku: a dry-brush black ink edge, ONE long black brush line along the left side looping into a knot whose cut end hangs loose, a few brush strokes, one small red seal stamp, a thin gold leaf touch on the knot only, lots of empty space",
('wave','common'):"Hokusai woodblock print style: a thin Prussian blue outline border with small wave crest and cloud lines in the corners, flat blue tones, clear dark outline, a tiny wave crest shaped like a drop near the top, nothing else",
('wave','legendary'):"Hokusai woodblock print style: a border of Prussian blue wave and cloud lines all round, a rope-like knot made of wave lines at the top, flat blue tones, clear dark outline, a thin gold line on the knot only",
('tonga','common'):"Tongan bark cloth ngatu style: a thin border band of brown and black repeated small triangles and straight lines, a row of tiny ink drops in the band, geometric and simple, empty vellum middle",
('tonga','legendary'):"Tongan bark cloth ngatu style: a wide border of interwoven braided brown and black geometric bands with triangles all round, braided like a knot with one loose end, one gold thread in a single band only",
('india','common'):"Indian hand block print line painting style: a simple stepped border in indigo blue and madder red, a small ring of dots around one tiny ink drop at the top, empty vellum middle",
('india','legendary'):"Indian kolam line style: a stepped border in indigo and madder red with a leaf and sun rhythm, one continuous line knot with dots at the top, a thin gold line in the knot only"}
src='art/pixellab-cards-boosters/skelC/vellum_plain.png'
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
im=base64.b64encode(open(src,'rb').read()).decode()
r=A.call('create_image_pixflux',{"description":BASE+S[(st_,tier)],"init_image_base64":im,"init_image_strength":st,"width":216,"height":400,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"detailed shading","detail":"highly detailed","seed":seed})
jf='art/pixellab-cards-boosters/jobsC.json';J=json.load(open(jf))
J.setdefault(f'H_{st_}_{tier}',[]).append(dict(job=A.field(r,'job_id'),seed=seed,w=216,h=400,strength=st));json.dump(J,open(jf,'w'));print(st_,tier,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
