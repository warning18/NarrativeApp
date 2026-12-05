"""Pantheon backgrounds for the Tower level-up clan choice: 180x320 (shown x2), Apollo forced, 1 gen each. python3 art/pixellab-pantheon/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
STYLE="dark fantasy pixel art game background, ink look, pale cream marble and soot, deep black shadows, a straight front view of an ancient Greek temple, tall fluted columns, a triangular pediment with ominous faceless statues of gods, wide steps, three empty dark bays between the columns in the middle of the picture left clear and plain, braziers, cracks, ash and vines, no people, no text, no banners, "
S={
'A':"at dusk under a dark violet-grey sky, two iron braziers with amber flames on the steps, pale cream marble, calm and symmetrical",
'B':"a ruined temple half-buried in grey ash, broken columns, fallen blocks, ash drifting over the steps, pale cream marble stained with soot, a dim ash sky",
'C':"a temple standing inside a vast dark cavern hall, lit from above by one shaft of pale light falling on the pediment, pale cream marble glowing against black stone",
}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def main():
    jf='art/pixellab-pantheon/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 401
    pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
    for k in only:
        r=A.call('create_image_pixflux',{"description":STYLE+S[k],"width":180,"height":320,"no_background":False,"color_image_base64":b64(pal),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
