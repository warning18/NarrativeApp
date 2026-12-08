"""Ink tabs pieces (Manager/UX-2 list of 17): pixflux, Tower 17-colour palette forced, transparent, 1 gen each. python3 art/pixellab-inktabs/gen.py <key> <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
PAL=[0x090A14,0x10141F,0x151D28,0x202E37,0x394A50,0x577277,0x819796,0xA8B5B2,0xC7CFCC,0xEBEDE9,0x411D31,0x752438,0xA53030,0xC9C2A6,0xE7E1CD,0x28283A,0x8B9BA0]
pi=Image.new('RGBA',(17,1))
for i,c in enumerate(PAL):pi.putpixel((i,0),((c>>16)&255,(c>>8)&255,c&255,255))
pi=pi.resize((170,10),Image.NEAREST)
S="pixel art, dark chiselled stone in teal-grey tones with a thin black ink outline, like a dungeon tower wall, no text, no letters, no numbers, flat front view, "
D={
'edge':(S+"a long horizontal strip: the top edge of a torn-paper and chipped-stone panel, ragged chipped upper edge, solid dark stone below it, seamless horizontal repeat","192x16"),
'tag':(S+"a hanging tab tag made of dark cloth and stone with a pointed bottom, a thin pale gold edge, a small rivet at the top, empty centre","48x72"),
'seal':(S+"a round seal ring made of carved dark stone with a thin pale rim and an empty dark centre, circular, symmetrical","64x64"),
'radar_old':(S+"a round disc of aged parchment with ink stains and dark smudged edges, an ink-wash circle, empty, symmetrical","160x160"),
'slot':(S+"a round empty slot token of dark carved stone with a thin pewter rim and a dark inside, circular","48x48"),
'plinth_old':(S+"a flat wide low stone plinth seen from the front, with a dark shadow ellipse under it","64x20"),
'radar':("pixel art, a round disc of pale aged parchment, soft cream and light tan tones with faint brown ink-wash stains and a soft darker rim, calm and light and mostly empty in the middle so a grid can be drawn over it, no text, no letters, symmetrical, flat","160x160"),
'plinth':("pixel art, a plain stone plinth: one smooth low rectangular slab of grey stone with a chamfered top edge and a dark shadow beneath, smooth faces, no bricks, no brick joints, no texture lines, front view, no text","64x20"),
'face_row':(S+"a long horizontal dark stone strip with a thin pewter edge line along the top and bottom, plain, seamless horizontal repeat","192x20"),
'badge':(S+"a small round stone token with a thin pale rim and an empty dark centre","20x20"),
'head':("pixel art silhouette icon of a knight's helmet, flat mid grey (577277) with a darker grey edge, transparent background, no text","24x24"),
'weapon':("pixel art silhouette icon of a sword pointing up, flat mid grey (577277) with a darker grey edge, transparent background, no text","24x24"),
'banner':("pixel art silhouette icon of a hanging banner flag on a pole, flat mid grey (577277) with a darker grey edge, transparent background, no text","24x24"),
'body':("pixel art silhouette icon of a chest armour breastplate, flat mid grey (577277) with a darker grey edge, transparent background, no text","24x24"),
'legs':("pixel art silhouette icon of a pair of armoured trousers greaves, flat mid grey (577277) with a darker grey edge, transparent background, no text","24x24"),
'feet':("pixel art silhouette icon of a single leather boot, flat mid grey (577277) with a darker grey edge, transparent background, no text","24x24"),
}
k,seed=sys.argv[1],int(sys.argv[2]);d,sz=D[k];w,h=map(int,sz.split('x'))
if w<32:
    r=A.call('create_image_pixen',{"description":d,"width":w,"height":h,"no_background":True,"outline":"single color black outline","detail":"medium detail","seed":seed})
else:
  r=A.call('create_image_pixflux',{"description":d,"width":w,"height":h,"no_background":True,"color_image_base64":b64(pi),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-inktabs/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,sz,[l for l in r.split('\n') if 'cost' in l or 'rror' in l][:2])
