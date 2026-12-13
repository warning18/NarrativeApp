"""Element overlays 128x64: still (pixflux, Apollo) then animate_image 8 frames. python3 art/pixellab-elements/gen.py still|anim key [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-elements/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
T="pixel art, transparent background, a wide horizontal frame of effect around an empty clear middle where a word will be written, effect only along the left, right, top and bottom edges, nothing in the centre, no text, no letters, no character, "
P={'fire':(T+"licking orange and yellow flames rising behind and around the empty middle, embers floating, dark red base","the flames flicker and lick upward around the empty middle, embers drift up"),
'shock':(T+"two large forked yellow-white lightning bolts, one on the far left and one on the far right of the picture, jagged and branching, with small blue-white electric sparks and arcs between them, the middle is empty","the lightning bolt flashes and crackles, blue-white electric sparks and arcs jump off it, it flickers bright and dim"),
'frost':(T+"many pale blue ice crystals and frost shards growing thickly along all four edges framing an empty middle, white snow sparkles, icicles hanging from the top","the ice crystals glint and sparkle, frost shimmering, snow sparkles twinkling around the empty middle")}
mode,k=sys.argv[1],sys.argv[2];seed=int(sys.argv[3]) if len(sys.argv)>3 else 11
if mode=='still':
    r=A.call('create_image_pixflux',{"description":P[k][0],"width":128,"height":64,"no_background":True,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":seed})
else:
    f=Image.open(f'art/pixellab-elements/raw/{k}_still.png').convert('RGBA')
    r=A.call('animate_image',{"action":P[k][1],"frame_count":8,"first_frame_base64":b64(f),"no_background":True,"seed":seed})
J.setdefault(k+'_'+mode,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,mode,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
