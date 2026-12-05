"""Ink-style die face plates, 48x48, per-die forced palette (greys + one wash ramp), 1 gen each. python3 art/pixellab-dice/gen_ink.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
GREY='090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9'.split()
RAMP={'flame':'411D31 752438 A53030 CF573C F2C14E'.split(),'frost':'3C5E8B 4F8FBA 73BED3 A4DDDB'.split(),'void':'402751 7A367B A23E8C 1E1D39'.split(),'liora':'19332D 25562E 468232 75A743'.split()}
B="pixel art square ink painting texture, hand-inked brush strokes on a dark ink ground with a thin pale cream hand-inked double line frame around the edge, the middle calm, plain and low contrast, flat top-down view filling the whole square, no dots, no round spots, no orbs, no circles, no symbol, no text, "
K={
'flame':B+"a rust-red ink wash with thin dark crack strokes and a few pale cream crack lines near the edges",
'frost':B+"a pale blue ink wash with thin pale frost strokes like feathered ice lines near the edges",
'void':B+"a violet ink wash with thin vein strokes and a faint swirl line near the edges",
'liora':B+"a green ink wash with thin wood grain strokes and a few small leaf strokes near the edges",
}
def pal(k):
    cs=[H(c) for c in GREY+RAMP[k]];im=Image.new('RGBA',(len(cs),1))
    for i,c in enumerate(cs):im.putpixel((i,0),c+(255,))
    b=io.BytesIO();im.resize((len(cs)*4,4),Image.NEAREST).save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
GROUND={'flame':'4A1E28','frost':'263E52','void':'2A1D42','liora':'1B3A30'}
def init(k,st=None):
    im=Image.new('RGBA',(48,48),H(GROUND[k])+(255,))
    for i in range(48):
        for j in range(48):
            e=min(i,j,47-i,47-j)
            if e<2:im.putpixel((i,j),H('EBEDE9')+(255,))
            elif e==3:im.putpixel((i,j),H('A8B5B2')+(255,))
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def main():
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(K);seed=int(sys.argv[2]) if len(sys.argv)>2 else 61
    jf='art/pixellab-dice/jobs_ink.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    for k in only:
        r=A.call('create_image_pixflux',{"description":K[k],"width":48,"height":48,"no_background":False,"color_image_base64":pal(k),**({"init_image_base64":init(k),"init_image_strength":int(os.environ["STR"])} if os.environ.get("STR") else {}),"outline":"lineless","shading":"flat shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
