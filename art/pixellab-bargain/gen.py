"""Bargain characters (Narrative's): 64x64 chibi figures in the Tower NPC style, create_image_pixflux img2img from the Tally-Clerk figure, hero palette forced, 1 gen per try.
python3 art/pixellab-bargain/gen.py [ids] [seed] [strength]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
D={
'broker':"a lean Crow factor in a long dark coat with a black hood and a dark red scarf, holding a big iron ladle in one hand and a long open ledger under the other arm",
'ember':"a penitent woman in a grey-brown hooded robe with a rope belt, carrying a small smoking brazier of glowing embers in her hands",
'croupier':"a pale long-dead dealer in a fine dark green coat and waistcoat and a top hat, holding a fanned worn deck of playing cards in one hand",
'smith':"a broad smith in a leather apron with a soot-black face and cloth bands wrapped over his ears, holding a big iron hammer",
'courtier':"a slender polite courtier in a teal and green velvet coat with a high collar and a pale face, holding a long quill pen and a small scroll",
}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 and sys.argv[1] else list(D)
seed=int(sys.argv[2]) if len(sys.argv)>2 else 231;st=int(sys.argv[3]) if len(sys.argv)>3 else 80
base=Image.open('art/pixellab-bargain/clerk_today.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
jf='art/pixellab-bargain/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
for k in only:
    d="pixel art chibi character, standing, slightly turned to the right, full body, "+D[k]+", same style and size as the init figure, dark outline, no background"
    r=A.call('create_image_pixflux',{"description":d,"width":64,"height":64,"no_background":True,"view":"side","init_image_base64":b64(base),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
    jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
