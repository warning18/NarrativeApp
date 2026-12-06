"""Tower event vignettes redrawn in the original ink style: 192x128, five colours forced, 1 gen each. python3 art/pixellab-events/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in 'E7E1CD C9C2A6 090A14 28283A A53030'.split()]
CP="cut paper art, bold flat shapes cut from black paper on a plain cream paper background, hard soft-edged shadows, very simple clean shapes, a single clear subject centred, flat colours of black, dark navy, cream, beige and one deep red only, no text, no letters, no gradients, no noise, "
S={
'setback':CP+"a big black stone staircase seen from the side, one cracked step breaking away, and one thick red arrow bending downward across the stairs",
'rival':CP+"two huge crossed curved swords, black, over a large red disc",
'shortcut':CP+"a tall arched doorway in a cream wall, black inside, a short stair going up inside it and one big red arrow pointing up the stair",
'parley':CP+"a tall armoured guard shown as a black silhouette with a pointed helmet, standing in front of a narrow stair, holding a long spear across the stair with one hand and raising the other open hand, a red sash",
'merchant':CP+"a hanging iron lantern with a red glow above a small table with three jars and a purse on it, black shapes",
'bargain':CP+"a pair of balance scales, one pan low holding a pile of black coins, the other pan high holding one big red gem",
}
S['setback']=CP+"a clean black stone staircase going up to the right, and a large thick red arrow pointing steeply DOWN toward the bottom left, along the front of the stairs, flat simple shapes"
S['shortcut']=CP+"a tall arched doorway in the middle of a cream wall, black inside, three light steps inside the door going up, a few black leaves on each side, and one big red arrow pointing up toward the door, clean flat shapes"
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def pal_img():
    im=Image.new('RGB',(len(PAL),1))
    for i,c in enumerate(PAL):im.putpixel((i,0),c)
    return im.resize((len(PAL)*8,8),Image.NEAREST)
def main():
    jf='art/pixellab-events/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 1101
    for k in only:
        r=A.call('create_image_pixflux',{"description":S[k],"width":192,"height":128,"no_background":False,"color_image_base64":b64(pal_img()),"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
