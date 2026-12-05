"""Sample die face plates, 48x48, Apollo forced, calm centre (1 gen each). python3 art/pixellab-dice/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
B="pixel art square texture of a game die face, flat top-down view filling the whole square, no border, no symbol, no text, the middle calm and plain with low contrast so a small icon reads on it, carved detail only along the edges and corners, "
K={
'void2':'',
'flame':B+"dark red-brown ember stone, the whole middle a plain flat dark brown with no dots, no orbs, no lights, only thin glowing orange cracks along the border and corners",
'frost':B+"deep blue-grey ice with pale cyan facets and frost crystals near the edges and corners",
'void':B+"near-black violet glass, the whole middle a plain flat dark violet with no dots, no orbs, no lights, only a few faint stars and a soft glint along the border and corners",
'liora':B+"deep green living wood grain with small leaf buds and tiny vines creeping in from the edges and corners",
}
V2="pixel art square tile, a violet glass tile with veins, flat top-down view filling the whole square, a carved stone border, plain calm dark violet middle with low contrast, thin faint violet veins and a faint swirl only near the edges, no dots, no round spots, no orbs, no circles, no symbol, no text"
def main():
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(K);seed=int(sys.argv[2]) if len(sys.argv)>2 else 11
    pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA');b=io.BytesIO();pal.save(b,'PNG');p64=base64.b64encode(b.getvalue()).decode()
    jf='art/pixellab-dice/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    for k in only:
        r=A.call('create_image_pixflux',{"description":(V2 if k=='void2' else K[k]),"width":48,"height":48,"no_background":False,"color_image_base64":p64,"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
