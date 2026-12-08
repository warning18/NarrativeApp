"""Second test, keep the current style: img2img from the current warrior figures (48 px, hero palette): orc beefier, voidkin without horns and with small eyes. python3 art/pixellab-hero-adult/gen2.py <orc|voidkin> <south|east> <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
k,dr,seed,st=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
D={'orc':"a massive green-skinned orc warrior with a huge muscular body: extremely broad square shoulders, a wide barrel chest, very thick muscular arms and thick legs, a big heavy square jaw with two small tusks, a bigger body than head, grey steel shoulder plates and a chest plate over a brown belt and boots, a short sword",
'voidkin':"a pale ashen grey-blue voidkin warrior with pointed ears, a small violet void mark on the forehead, long black hair, NO horns at all, small dark human-sized eyes, grey steel shoulder plates and a chest plate over a brown belt and boots, a short sword"}
view='front view' if dr=='south' else 'side view facing east'
src=Image.open(f'art/pixellab-hero-doll/turntable/{k}_warrior/{dr}.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
d=f"pixel art chibi hero, {view}, {D[k]}, same art style, same palette and same size as the init image, clean dark outline, no background"
r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"side" if dr!='south' else "low top-down","init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
jf='art/pixellab-hero-adult/jobs2.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(f'{k}_{dr}',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,dr,J[f'{k}_{dr}'][-1])
