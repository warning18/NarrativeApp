"""Card details panels 96x80 (pixflux, palette = colours of the matching colourful ground, 1 gen a try).
python3 art/pixellab-panels/gen.py key:seed ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
import numpy as np
G='art/handoff/card-backgrounds/'
def pal_of(*kinds):
    cols=[]
    for k in kinds:
        a=np.array(Image.open(G+f'card_bg_{k}.png').convert('RGB')).reshape(-1,3)
        u,c=np.unique(a,axis=0,return_counts=True)
        for x,n in zip(u,c):
            t=tuple(int(v) for v in x)
            if n>20 and t not in cols:cols.append(t)
    im=Image.new('RGB',(len(cols)*16,16))
    for i,c in enumerate(cols):im.paste(c,(i*16,0,i*16+16,16))
    return im
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
T="pixel art texture seen straight on filling the whole picture edge to edge, the middle completely plain, calm and low contrast so lines of text can sit on it, detail only along the edges and corners, flat, no objects, no text, "
P={
'A':(('skill',),T+"an aged parchment panel with a clearly visible thin dark brown inked double border line drawn 5 pixels inside the edge all the way round, small ink stains and tiny worn marks at the corners, warm cream and tan"),
'Bskill':(('skill',),T+"old parchment paper, curled worn edges, faint ink stains at the corners, warm cream and tan"),
'Bgear':(('gear',),T+"a worn tan leather hide, stitched seam along the edges, small brass studs in the corners, scuffs at the edges"),
'Bpotion':(('potion',),T+"pale sage green apothecary linen cloth with a visible coarse woven weave texture, a darker stitched hem along the edges and a few faint ring stains in the corners"),
'Bdie':(('die',),T+"a pale dice tray felt panel with a worn wooden rim and small chips at the corners"),
'Bspell':(('spell',),T+"a dark navy inked spellbook page with a thin slate frame and small star marks at the corners"),
'Bpurse':(('purse',),T+"a rough burlap sack cloth, coarse stitched edge, a faint coin ring stain in one corner"),
'spell2':(('spell',),T+"a flat dark slate navy inked page filling the entire picture right to the edges with no margin, a thin grey slate frame line only one pixel from the very edge all the way round, tiny 6 pixel corner ornaments, no shadow, no drop shadow, no border outside the frame, the centre a large calm flat plain dark slate area"),
'C':(('skill','gear','spell'),T+"an ornate shared frame in worn slate grey and brass with small corner flourishes and a thin double rule, the inside a calm plain cream paper"),
}
jf='art/pixellab-panels/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else []
for a in sys.argv[1:]:
    k,_,s=a.partition(':');seed=int(s or 21);kinds,d=P[k]
    r=A.call('create_image_pixflux',{"description":d,"width":96,"height":80,"no_background":False,"color_image_base64":b64(pal_of(*kinds)),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":seed})
    J.append({'key':k,'seed':seed,'job':A.field(r,'job_id')});json.dump(J,open(jf,'w'));print(a,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
