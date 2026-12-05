"""Rocky border foreground: 3 rough stone textures 64x64, Apollo forced, 1 gen each. python3 art/pixellab-border/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
B="dark fantasy pixel art texture filling the whole square, a rough cave wall of dark grey stone seen straight from the front, ink look, deep black cracks and soot, muted cool greys, flat, even, no light source, no objects, no ground, no sky, no text, "
S={
'a':"large rough grey stone blocks with dark cracks between them",
'b':"jagged dark grey rock with sharp ridges and deep black cracks and soot stains",
'c':"rough weathered stone with small chips and pits and a few pale grey edges",
}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def main():
    jf='art/pixellab-border/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 701
    pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
    for k in only:
        r=A.call('create_image_pixflux',{"description":B+S[k],"width":64,"height":64,"no_background":False,"color_image_base64":b64(pal),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
