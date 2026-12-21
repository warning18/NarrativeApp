"""Tower card emblems 96x64: img2img from today's vignette (init), the cards' five ink colours forced. python3 art/pixellab-emblems/gen.py <key[:seed[:strength]]> ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-emblems/ink5_palette.png').convert('RGBA')
T='assets/visuals/tower_cards/'
S="pixel art vignette, a single bold black emblem with red accents drawn on a flat cream ground with a khaki diagonal shadow, only cream, khaki, black, dark slate and red, flat shapes, centred, no text, "
P={'skill':(T+'skill_none.png',S+"a new skill symbol: a bold black quill pen planted in a round red ink drop, the nib pointing down, simple and iconic"),
'upgrade':('art/pixellab-emblems/raw/skill_1.png',S+"the same black quill in a red ink drop symbol, with three bold red upward pointing chevron arrows (^ ^ ^) stacked above it"),
'gear':(T+'loot_equipment.png',S+"a big bold black blacksmith anvil seen from the side with a glowing red hot sword blade lying on top of it, simple and iconic"),
'bundle':(T+'loot_item.png',S+"two potion flasks standing side by side, a round red flask and a tall slender black flask with a cork, no scroll"),
'spell':(T+'loot_item.png',S+"a single rolled up parchment scroll tied with a red ribbon and a red wax seal, no flask")}
jf='art/pixellab-emblems/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[1:]:
    k,*rest=arg.split(':');seed=int(rest[0]) if rest else 17;st=int(rest[1]) if len(rest)>1 else 100
    ip,desc=P[k];args={}
    if st>0:args={"init_image_base64":b64(Image.open(ip).convert('RGBA')),"init_image_strength":st}
    r=A.call('create_image_pixflux',{"description":desc,"width":96,"height":64,"no_background":False,**args,"color_image_base64":b64(pal),"outline":"lineless","shading":"flat shading","detail":"medium detail","seed":seed})
    J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
