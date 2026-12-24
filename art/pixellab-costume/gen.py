"""Nine costume characters from existing chibi fighters (stills, south view), pixflux img2img, 64x64 canvas, 1 gen a try.
python3 art/pixellab-costume/gen.py <id> <seed> <strength> [base]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
BASE="chibi pixel art character seen from the front, big head, thick clean dark outline, flat colours, proud and dignified, dark brown skin, invented face, full body, standing, feet at the bottom, "
P={
'1a':BASE+"a lean young woman duelist, a tall black cylinder hat with a flat top made of black cloth (not straw), rows of small white cowrie shells sewn on it, and a red band, a band of white paint across the eyes, white marks on lip and chin, thick red beads round the neck, long red ribbons flying from her wrist, black cloth over one shoulder, a thin curved blade in her hand",
'2a':BASE+"a broad heavy middle-aged man, a huge very wide flat disc-shaped bright red hat (much wider than the shoulders), a double string of wooden beads hanging from its brim beside the face, one white shell on the brow, layers of black red and bone beads, bright blue cloth with a bold pattern over one shoulder, holding a long wooden pole with a big axe blade at its top, clearly visible beside him",
'3a':BASE+"a young lean man hunter, a woven straw crown with loose fibres, shells and a spotted band, gold dots painted on cheeks and brow, a bamboo collar, a silver bead strap across the chest, a dark brown tunic with spotted strips, a long spear with a steel tip held upright in one hand and a small round brown shield in the other, both clearly visible",
}
k,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]);base=sys.argv[4] if len(sys.argv)>4 else 'art/pixellab-enemies2/style/ronin_main_south.png'
src=Image.open(base).convert('RGBA');w,h=src.size
pad=Image.new('RGBA',(64,64),(0,0,0,0));pad.alpha_composite(src,((64-w)//2,64-h-4))
r=A.call('create_image_pixflux',{"description":P[k],"width":64,"height":64,"no_background":True,"init_image_base64":b64(pad),"init_image_strength":st,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-costume/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed,st=st,base=base));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
