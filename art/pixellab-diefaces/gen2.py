"""Die faces 2..6: img2img of each style's sample tile with a different wear. python3 art/pixellab-diefaces/gen2.py <style> <n 2..6> [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
src={'A':'A_1','B':'B_0','D':'D_0'}
C="a single square die-face tile seen straight on from the front, filling the whole picture edge to edge, a plain empty calm flat central area where a symbol will be placed, a neutral edge in the same material, no symbol, no numbers, no text, pixel art, dark fantasy, "
BASE={'A':C+"inked parchment paper with a stitched dotted border just inside the edge, warm cream paper, hand-inked",
'B':C+"carved dark Tower stone, grey-teal chiselled stone with an inset bevelled square panel and chipped edges",
'D':C+"engraved bone ivory, cream and pale grey bone with a thin engraved line border"}
WEAR={'A':["a faint ink stain blot in one corner","a soft vertical fold crease across the paper","a small burnt brown edge at one corner","a few ink speckles and a smudge","a tiny tear notch in the edge and a water ring"],
'B':["fine chisel marks across the panel","a crack running through one corner of the bevel","a chipped corner and some moss-dark dirt","a few pitted scratches and worn edges","a hairline crack and a darker weathered patch"],
'D':["a few hairline cracks near one corner","a small chip off one edge","a tiny yellowed stain and fine scratches","fine scratches and a worn corner","a hairline crack across and a small chip"]}
k,n=sys.argv[1],int(sys.argv[2]);seed=int(sys.argv[3]) if len(sys.argv)>3 else 40+n
init=Image.open(f'art/pixellab-diefaces/raw/{src[k]}.png').convert('RGBA')
r=A.call('create_image_pixflux',{"description":BASE[k]+", "+WEAR[k][n-2],"width":128,"height":128,"no_background":False,"init_image_base64":b64(init),"init_image_strength":int(os.environ.get("STR","150")),"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-diefaces/jobs2.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(f'{k}{n}',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,n,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
