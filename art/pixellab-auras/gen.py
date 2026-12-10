"""Hero-buff auras: 96x96 stills (pixflux, Apollo, lineless) then animate_image 8 frames (2 gens). python3 art/pixellab-auras/gen.py still|anim [keys]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-auras/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
T="pixel art, transparent background, seen from the front, the middle of the picture left empty because a character stands there, the effect around and under the feet, no character, no text, "
P={
'mana':(T+"a glowing blue magic ring flat on the ground drawn as a perspective ellipse at the bottom, with pale blue light columns and small sparkling motes rising around the empty centre","the ring on the ground lighting up, the light columns and motes rising and swirling upward around the centre, then settling into a soft glow"),
'heal':(T+"a shower of green and gold light streaks falling from above like rain, with small sparkles landing on the ground around the centre","the green and gold streaks of light falling down from above and landing in sparkles on the ground"),
'shield':(T+"a translucent glowing blue energy dome with a hexagon pattern around the empty centre, plus a shield-shaped plate of light in front","the shield and dome flashing into place, the hexagons rippling across the surface, a soft pulse"),
'stone':(T+"six tall grey stone slabs standing upright in a circle around a completely empty transparent centre, a thin dark crack ring on the ground under the slabs, no filled ground inside the circle, dust at the base","the ground ring cracking, then the grey stone slabs rising up out of the ground one by one and locking together into a shell"),
'radiance':(T+"a narrow soft shaft of pure white and pale gold light falling straight down from above, no brown colour, a glowing white-gold halo ring flat on the floor at its base, empty centre","the shaft of light pouring down from above and the halo ring on the floor pulsing and brightening, then softly fading"),
'shout':(T+"three thin concentric white ring waves spreading on the ground drawn as flat perspective ellipses, and many small white embers floating upward above them, only white and light grey, no figure, no person","the white rings expanding outward on the ground, the embers rising upward, then fading")}
mode=sys.argv[1];keys=sys.argv[2:] or list(P)
for k in keys:
    if mode=='still':
        r=A.call('create_image_pixflux',{"description":P[k][0],"width":96,"height":96,"no_background":True,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":61})
        J.setdefault(k+'_still',[]).append(A.field(r,'job_id'))
    else:
        f=Image.open(f'art/pixellab-auras/raw/{k}_still.png').convert('RGBA')
        r=A.call('animate_image',{"action":P[k][1],"frame_count":8,"first_frame_base64":b64(f),"no_background":True,"seed":5})
        J.setdefault(k+'_anim',[]).append(A.field(r,'job_id'))
    json.dump(J,open(jf,'w'));print(k,mode,[l for l in r.split('\n') if 'cost' in l],flush=True)
