"""Tower Dice tab: a stone alcove and objects (pixflux, Tower ink palette forced, lineless-ish, transparent). python3 art/pixellab-alcove/gen.py <key> <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
PAL=[0x090A14,0x10141F,0x151D28,0x202E37,0x394A50,0x577277,0x819796,0xA8B5B2,0xC7CFCC,0xEBEDE9,0x411D31,0x752438,0xA53030,0xC9C2A6,0xE7E1CD,0x28283A,0x8B9BA0]
pi=Image.new('RGBA',(17,1))
for i,c in enumerate(PAL):pi.putpixel((i,0),((c>>16)&255,(c>>8)&255,c&255,255))
pi=pi.resize((170,10),Image.NEAREST)
D0={'alcove':("pixel art a deep arched niche carved into a dark grey stone dungeon wall, seen from the front, an empty rounded recess with a stone arch frame, chiselled blocks around it and a shadowed back wall inside, dark ink style, no object, no character","96x128"),
'pedestal':("pixel art a small round stone pedestal column with a flat top, carved ring, dark grey stone with cracks, seen from the front, dark ink style, no object on top","64x48"),
'altar':("pixel art a low rough stone altar slab with two steps and a few red wax-stained runes, dark grey stone, seen from the front, dark ink style, nothing on top","64x48"),
'brazier':("pixel art a small iron brazier bowl on three legs holding dark grey ash and a single faint red ember glow, no tall flames, not a bonfire, seen from the front, dark ink style","64x48")}
D={'alcove_ink':("ink drawing in pixel art: a tall arched niche in a stone wall, front view, bold thick black ink outline around every stone block, flat fills in only three greys, an empty dark recess inside, hand-inked woodcut look, no shading gradients, no object","96x128"),
'pedestal_ink':("ink drawing in pixel art: a very simple stone pedestal, a plain cylinder with a wider base slab and a wider flat top slab, front view, bold thick black ink outline, exactly three flat grey tones, clean shapes, no cracks, no texture, nothing on top","64x48")}
k,seed=sys.argv[1],int(sys.argv[2]);d,sz=D[k];w,h=map(int,sz.split('x'))
r=A.call('create_image_pixflux',{"description":d,"width":w,"height":h,"no_background":True,"color_image_base64":b64(pi),"outline":"single color black outline","shading":"flat shading","detail":"low detail","seed":seed})
jf='art/pixellab-alcove/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,[l for l in r.split('\n') if 'cost' in l][:1])
