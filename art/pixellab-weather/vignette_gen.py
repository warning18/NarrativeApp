"""Tower weather pop-in vignettes in the event-vignette style: 192x128, five colours forced, 1 gen each. python3 art/pixellab-events/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in 'E7E1CD C9C2A6 090A14 28283A A53030'.split()]
CP="cut paper art, bold flat shapes cut from black paper on a plain cream paper background, hard soft-edged shadows, very simple clean shapes, a single clear subject centred, flat colours of black, dark navy, cream, beige and one deep red only, no text, no letters, no gradients, no noise, "
S={
'rain':CP+"heavy rain falling in many thin slanted black lines over a black arched stone gateway, a few round ripples on the wet ground in front, one small red lantern glow in the arch, clean flat shapes",
'storm':CP+"a tall black tower with a narrow window, a huge jagged deep red lightning bolt striking down beside it from a dark cloud band at the top, slanted rain lines, clean flat shapes",
'fog':CP+"a few black bare tree trunks and a black stone pillar fading into thick horizontal cream and beige fog bands that hide their lower parts, calm, clean flat shapes",
'dust':CP+"a flat dry plain with one black dead tree and a black rock, a huge swirling beige and cream dust cloud filling the middle of the picture and rolling over the ground, thin dusty haze, no red, clean flat shapes",
'sandstorm':CP+"a small hooded black figure leaning forward in the middle, the whole picture covered in thick horizontal beige and black streaks of blown sand, the air full of sand lines, a dim deep red sun barely visible behind, clean flat shapes",
'ash':CP+"a burnt black ruined archway and broken walls, many small black and beige flakes of ash falling in the air, a deep red ember glow low behind the ruin, clean flat shapes",
'snow':CP+"a lone black bare tree and a black fence on white snowy ground, many cream and beige snowflakes falling in a thick curtain, one tiny red lantern in the distance, clean flat shapes",
}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def pal_img():
    im=Image.new('RGB',(len(PAL),1))
    for i,c in enumerate(PAL):im.putpixel((i,0),c)
    return im.resize((len(PAL)*8,8),Image.NEAREST)
def main():
    jf='art/pixellab-weather/jobs_vignettes.json';jobs=(lambda d:d if isinstance(d,dict) else {})(json.load(open(jf))) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 1201
    for k in only:
        r=A.call('create_image_pixflux',{"description":S[k],"width":192,"height":128,"no_background":False,"color_image_base64":b64(pal_img()),"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
