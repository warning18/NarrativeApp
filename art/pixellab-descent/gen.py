"""The Green Descent plates, 180x320 (shown x2), ink greys + 4 muted greens + amber forced, 1 gen each. python3 art/pixellab-descent/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in '090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 EBEDE9 19332D 25562E 468232 75A743 884B2B DE9E41'.split()]
def pal_img():
    im=Image.new('RGB',(len(PAL),1))
    for i,c in enumerate(PAL):im.putpixel((i,0),c)
    return im.resize((len(PAL)*8,8),Image.NEAREST)
STYLE="dark pixel art game background, ink look, deep black shadows, dark cool stone in a few flat tones with muted dark green moss and leaves, one warm amber light as the only spot colour, clean and calm, no rain, no fog, no particles, no people, no creatures, no text, "
S={
'hall':"inside a great overgrown ruined hall of the giants' age, tall cracked stone pillars wrapped in roots and ferns, a green leaf roof far above letting in a little light, a wide empty stone floor",
'rootstair':"a narrow ancient stone staircase going down, half eaten by thick roots that cross the steps and the walls, dark and cramped, moss on the steps",
'nave':"a flooded ruined stone nave, still dark water covering the floor, tall broken arches, shafts of light from a hole in the roof, ferns on the ledges",
'hand':"inside a cavern, a colossal stone hand carved by giants lying palm up, each huge finger a path, moss and vines on it, a flat stone palm in front",
'cistern':"a round stone cistern, a quiet pool lit softly from below, glowing faintly amber, wet stone and ferns around, calm and odd",
'gardener':"a round root chamber at the very bottom of a well, thick roots covering the walls and ceiling, a still dark pool in the middle, a single small amber lantern, watered earth, solemn and sleepy",
}
S['gardener']="inside a round chamber completely grown through with roots, thick tangled roots covering the walls, the floor and the ceiling like a cage, a bed of dark watered earth, one small amber lantern hanging from a root, a worn watering can on the earth, a low seat made of roots, no well, no pool, no stone ring"
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def main():
    jf='art/pixellab-descent/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 201
    for k in only:
        r=A.call('create_image_pixflux',{"description":STYLE+S[k],"width":180,"height":320,"no_background":False,"color_image_base64":b64(pal_img()),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
