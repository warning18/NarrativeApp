"""Showpiece attack strips: stills (pixflux, Apollo, lineless; 96x96 or 64x64) then animate_image 8 frames. python3 art/pixellab-showpieces/gen.py still|anim [keys]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-showpieces/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
T="side view, pixel art, transparent background, dark fantasy, no character, no text, "
P={
'sw_arm':(96,T+"a bony skeletal arm and hand clawing up out of the ground, pale bone white with dark gaps, fingers spread and reaching up to the right","the skeletal hand clawing upward and reaching, the fingers curling, then gripping"),
'sw_skull':(96,T+"a skull with an open jaw rising out of the ground with bony fingers around it, pale bone white","the skull rising up out of the ground with its jaw opening wide, then lunging forward"),
'sw_mound':(96,T+"a waist-high heaped mound of bones, skulls and dark earth, with bony arms reaching out of it","the mound of bones heaving up, rising, holding, and then collapsing back down in a cloud of dust"),
'hand_open':(96,T+"a giant pale blue-white spectral ghost hand, open palm with long fingers reaching in from the left, translucent glowing","the giant spectral hand reaching in with its fingers opening wide, then hovering"),
'hand_sword':(96,T+"a huge pale blue-white spectral ghost hand that fills most of the picture, a big fist with four thick fingers and a thumb closed tightly around the handle of a long straight sword whose blade points to the right, the hand much bigger than the sword hilt, glowing","the giant hand gripping the sword swinging it in one enormous straight cut to the right, a streak of light following the blade"),
'serp_head':(96,T+"a giant serpent head with open jaws and long white fangs striking down to the right, dark green scales with a yellow eye","the serpent head striking forward and down with its jaws open wide, the fangs flashing"),
'serp_body':(96,T+"a thick coiled segment of a giant dark green serpent body with scales and a yellow belly","the serpent body coil sliding and rippling along its length"),
'crack':(64,T+"a flat ground seen from the side with a long jagged zigzag crack running across it, a dark gap in the crack, small grey rocks and pebbles flying up above it, no building, no gate","the ground cracking open fast with rocks flying up, then settling in dust"),
'wolves':(64,T+"a spectral blue wolf running to the right, translucent glowing ghost wolf, mid-stride, long legs stretched","the ghost wolf running at full gallop to the right, legs cycling, with a trail of light"),
'scythe':(64,T+"a giant spectral scythe with a long curved blade swinging, pale blue-white ghostly, a streak of light behind the blade","the scythe sweeping across in one wide arc, the blade leaving a bright trail, then fading")}
mode=sys.argv[1];keys=sys.argv[2:] or list(P)
for k in keys:
    s,d=P[k][0],P[k][1]
    if mode=='still':
        r=A.call('create_image_pixflux',{"description":d,"width":s,"height":s,"no_background":True,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":51})
        J.setdefault(k+'_still',[]).append(A.field(r,'job_id'))
    else:
        f=Image.open(f'art/pixellab-showpieces/raw/{k}_still.png').convert('RGBA')
        r=A.call('animate_image',{"action":P[k][2],"frame_count":8,"first_frame_base64":b64(f),"no_background":True,"seed":5})
        J.setdefault(k+'_anim',[]).append(A.field(r,'job_id'))
    json.dump(J,open(jf,'w'));print(k,mode,[l for l in r.split('\n') if 'cost' in l],flush=True)
