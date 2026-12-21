"""Three rare Tower merchants: keeper stills (img2img from the Stranger's clean keeper) and banners (pixflux 64x96). python3 art/pixellab-rare/gen.py <keeper|banner>_<die|pawn|scribe> [seed] [strength]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
S="chibi dark fantasy pixel art, seen from the side facing right, a hood or hat hiding the face in shadow, one pixel dark outline, transparent background, "
K={'knot':(48,S+"a small round-shouldered woman seated low on the stone wrapped in a dark undyed wool cloak with a wide madder rust-red hem pooling around her, the hood tied under the chin with a red thread, a long red thread trailing from one hand, small dice hanging on cords at her belt, madder red accents"),
'reli':(64,S+"a very tall thin figure standing straight as a candle in a near-black cloak falling to the ground in long folds, a high stiff collar like a halo in old gold, old gold trim on the hem, completely still, the face hidden in shadow"),
'die':(48,S+"a small hunched woman bent forward over a low bench, a dark brown cloak pinned back, a bone-coloured leather apron with amber trim, holding a metal file with an amber grip, a few bone shavings at her feet, amber honey accents"),
'pawn':(64,S+"a very tall straight man standing perfectly still in a long near-black coat with deep plum violet lining and hem, many open pockets hanging on the coat, a key on a chain at the belt, a deep hood, violet accents"),
'scribe':(64,S+"a thin tall figure in a LIGHT ash grey long robe that is clearly grey and not black, the long sleeves stained bright vermilion red ink from the hands to the elbow, holding a long white feather quill pen in one hand, a grey hood, vermilion red accents")}
B={'knot':"a tattered banner hanging from a pole, dark rust madder red cloth with torn ragged edges and long folds, a bold embroidered die bound with a loop of thread in a knot as the emblem, thread stitched edge lines, pixel art, straight on, transparent background, no text",
'reli':"a tattered banner hanging from a pole, near-black cloth with torn ragged edges and long folds, a bold old gold flame inside a pointed gothic arch as the emblem, old gold stitched edge lines, pixel art, straight on, transparent background, no text",
'die':"a tattered banner hanging from a pole, dark brown cloth with torn ragged edges and long folds, a large bold amber embroidered six-sided die split into two halves with a clear gap between them as the main emblem in the centre of the cloth, amber stitched edge lines, pixel art, straight on, transparent background, no text",
'pawn':"a tattered banner hanging from a pole, near-black cloth with torn ragged edges and long folds, a glowing violet key whose bit is a small door, violet stitched edge lines, pixel art, straight on, transparent background, no text",
'scribe':"a tall pale ash-grey page-like banner hanging from a pole with torn ragged edges and folds, a vermilion red quill crossing an open eye emblem, vermilion stitched edge lines, pixel art, straight on, transparent background, no text"}
a=sys.argv[1];kind,_,k=a.partition('_');seed=int(sys.argv[2]) if len(sys.argv)>2 else 7;st=int(sys.argv[3]) if len(sys.argv)>3 else 60
if kind=='keeper':
    size,desc=K[k];base=Image.open('art/handoff/merchant-new/keeper_clean_48.png').convert('RGBA')
    if size==64:
        big=base.resize((56,56),Image.NEAREST);init=Image.new('RGBA',(64,64),(0,0,0,0));init.alpha_composite(big,(4,8))
    else:init=base
    r=A.call('create_image_pixflux',{"description":desc,"width":size,"height":size,"no_background":True,"init_image_base64":b64(init),"init_image_strength":st,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
else:
    r=A.call('create_image_pixflux',{"description":B[k],"width":64,"height":96,"no_background":True,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-rare/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(a,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(a,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
