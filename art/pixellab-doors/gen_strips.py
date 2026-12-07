"""Door-step strips in the ink style: event, rest, shrine, cache at 192x64 (96x32 at x2), five colours forced, 1 gen each. python3 art/pixellab-doors/gen_strips.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in 'E7E1CD C9C2A6 090A14 28283A A53030'.split()]
CP="cut paper art, bold flat shapes cut from black paper on a plain cream paper background, soft-edged shadows, very simple clean shapes, a single clear subject centred, flat colours of black, dark navy, cream, beige and one deep red only, no text, no letters, no gradients, no noise, "
S={
'event':CP+"a tall doorway slightly open, black inside, a thin warm sliver of red light spilling out of the gap, and a large question mark shape standing in the shadow",
'rest':CP+"a small campfire with a bright red flame between two black rocks and three black logs, a few small sparks",
'shrine':CP+"a small stone altar with a red flame burning on top, a narrow black banner hanging behind it",
'cache':CP+"a black wooden chest with iron bands and a red clasp, the lid slightly open, standing on a stone floor",
}
S['shrine']=CP+"a large stone altar filling most of the picture, a red flame burning on top, a narrow black banner hanging behind it, big and bold"
S['cache']=CP+"a large black wooden chest with iron bands and a red clasp filling most of the picture, the lid slightly open, big and bold"
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def pal_img():
    im=Image.new('RGB',(len(PAL),1))
    for i,c in enumerate(PAL):im.putpixel((i,0),c)
    return im.resize((len(PAL)*8,8),Image.NEAREST)
def main():
    jf='art/pixellab-doors/jobs_strips.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 1201
    for k in only:
        r=A.call('create_image_pixflux',{"description":S[k],"width":192,"height":64,"no_background":False,"color_image_base64":b64(pal_img()),"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
