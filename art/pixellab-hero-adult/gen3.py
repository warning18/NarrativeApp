"""Third test: orc from the ORIGINAL orc in the dwarf's sturdy build; voidkin from test 2 with black skin, tinier eyes, short hair. python3 art/pixellab-hero-adult/gen3.py <orc|voidkin> <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
SRC={'orc':'art/pixellab-hero-doll/turntable/orc_warrior/south.png','voidkin':'art/pixellab-hero-adult/raw2/voidkin_south_0/get_image_0.png'}
D={'orc':"a green-skinned orc warrior with the same face and tusks, built like a sturdy dwarf: a stocky broad wide torso, short thick strong arms and thick legs, chunky and heavy, but taller than a dwarf, grey steel shoulder plates and chest plate over a red-brown belt and boots",
'voidkin':"a voidkin warrior with deep black skin, a very dark face with tiny small pale eyes, pointed ears, short black hair cut short above the ears, a small violet void mark on the forehead, NO horns, grey steel shoulder plates and chest plate over a brown belt and boots"}
src=Image.open(SRC[k]).convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
d=f"pixel art chibi hero, front view, {D[k]}, same art style, same palette and same size as the init image, clean dark outline, no background"
r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"low top-down","init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
jf='art/pixellab-hero-adult/jobs3.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,J[k][-1])
