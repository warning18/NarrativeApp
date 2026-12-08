"""Test of 3 painted effects: stills (pixflux, Apollo palette, no outline), then animate_image. python3 art/pixellab-skillfx/gen.py <key> still|anim ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-skillfx/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
STILL={
'basic_a':("pixel art motion streak: a single wide curved arc swipe of pure bright white and pale grey light in the shape of a crescent moon, thick in the middle and tapering at both ends, with a few tiny sparks, nothing else, no sword, no blade, no hand, no character","64x64"),
'fire_a':("pixel art fireball flying to the right: a big round ball of orange and yellow flame with a bright white-yellow core and a long trail of red embers and sparks behind it, no character","64x64"),
'foot_top':("pixel art giant stone titan foot with five stubby toes seen from the front, grey granite covered in moss and cracks, hanging high in the air and about to stamp down, dark fantasy, no character, no ground","96x144"),
'foot_down':("pixel art giant stone titan foot with five stubby toes planted on the ground, grey granite covered in moss and cracks, stamping down with a big burst of dust and flying rubble and a ring of shock around it, dark fantasy, no character","96x144"),
}
ANIM={'basic_a':"the crescent slash sweeping across fast, flaring bright and then fading to sparks",'fire_a':"the fireball flying forward then exploding into a burst of flame and embers that fades"}
k,mode=sys.argv[1],sys.argv[2]
if mode=='still':
    d,sz=STILL[k];w,h=map(int,sz.split('x'))
    r=A.call('create_image_pixflux',{"description":d,"width":w,"height":h,"no_background":True,"color_image_base64":b64(pal),"shading":"medium shading","detail":"medium detail","seed":int(sys.argv[3]) if len(sys.argv)>3 else 11})
    J.setdefault(k+'_still',[]).append(A.field(r,'job_id'))
else:
    first=Image.open(sys.argv[3]).convert('RGBA');a={"action":ANIM.get(k,"the stone foot slams down onto the ground, dust and rubble bursting out and then settling"),"frame_count":8,"first_frame_base64":b64(first),"no_background":True,"seed":5}
    if len(sys.argv)>4:a["last_frame_base64"]=b64(Image.open(sys.argv[4]).convert('RGBA'))
    r=A.call('animate_image',a);J.setdefault(k+'_anim',[]).append(A.field(r,'job_id'))
json.dump(J,open(jf,'w'));print(k,mode,list(J.values())[-1][-1],r[:150].replace('\n',' | '))
