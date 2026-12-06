"""Tower Stats and Gear sheets mock art: 4 chip icons (16 px pixen), a radar medallion (96 px) and a hero alcove (180x320), 1 gen each. python3 art/pixellab-sheets/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
NB="pixel art game icon, a bold simple silhouette with a thick near-black outline, flat colours, ink look, muted dark colours, one clear object filling the frame, no text, centred, "
ICON={
'hp':NB+"a heart, deep red with a dark shadow and a small pale highlight",
'armour':NB+"a kite shield, steel grey with a darker rim and a small pale highlight",
'damage':NB+"a straight sword pointing up, steel grey blade and a gold cross-guard",
'level':NB+"a small laurel wreath around a star, gold and dark green",
}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def main():
    jf='art/pixellab-sheets/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(ICON)+['medallion','alcove'];seed=int(sys.argv[2]) if len(sys.argv)>2 else 901
    pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
    def go(k,tool,a):
        r=A.call(tool,a);jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
    for k,t in ICON.items():
        if k in only:go(k,'create_image_pixen',{"description":t,"width":16,"height":16,"no_background":True,"outline":"single color black outline","detail":"low detail","seed":seed})
    if 'medallion' in only:go('medallion','create_image_pixflux',{"description":"dark fantasy pixel art, a round carved stone medallion seen from the front, a dark flat calm slate disc with a thin worn carved rim of cut stone blocks, nothing in the middle, no text, no symbol, no spokes, transparent outside the disc","width":96,"height":96,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
    if 'alcove' in only:go('alcove','create_image_pixflux',{"description":"dark pixel art game background, ink look, a stone alcove niche in a dark wall of the Tower, a low round stone pedestal at the bottom centre, a soft cool light from above falling on the middle, deep black shadows, the middle calm and empty, cool blue-grey stone in a few flat tones, no objects, no people, no text","width":180,"height":320,"no_background":False,"color_image_base64":b64(pal),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
if __name__=='__main__':main()
