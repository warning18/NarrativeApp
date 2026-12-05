"""Doll-theatre flats for the Tower fight scene: 7 cut-out props, transparent, Apollo forced, 1 gen each. python3 art/pixellab-flats/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
B="dark fantasy pixel art, a flat theatre cut-out stage prop seen straight from the front, ink look, deep black shadows, crisp edges, thin dark outline, muted colours, no background, no ground, no text, "
S={
'column':(24,96,B+"a tall whole fluted column of pale cream marble with a capital and a base, cracked, soot-stained"),
'column_broken':(24,64,B+"a broken fluted column of pale cream marble, the top snapped off with a jagged edge, cracked, soot-stained, a base"),
'brazier':(32,48,B+"an iron brazier on a tripod with a burning orange flame, dark iron, front view"),
'plants_a':(48,32,B+"a clump of dark green leaves and ferns, dense, flat, low, seen from the front"),
'plants_b':(48,32,B+"a clump of dark broad leaves and thorny vines with a few pale grey stalks, low, seen from the front"),
'chain':(16,64,B+"a hanging iron chain made of oval links, vertical, a ring at the top"),
'rubble':(48,32,B+"a pile of broken cream marble blocks and grey stones, low, seen from the front"),
}
S['column_broken']=(24,64,B+"a fluted column of pale cream marble broken off in the middle, only the lower half standing with a base, ending in a jagged break at the top, no capital, cracked, soot-stained")
S['plants_b']=(48,32,B+"a low bush of big dark green broad leaves, dense, dark green only, seen from the front")
S['chain']=(16,64,B+"a bold thick hanging iron chain with large oval links, light grey iron with dark outlines, vertical, a ring at the top")
S['plants_b']=(48,32,B+"a clump of dark green ferns and leaves, dense, flat, low, seen from the front, dark green leaves")
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def main():
    jf='art/pixellab-flats/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 601
    pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
    for k in only:
        w,h,t=S[k]
        r=A.call('create_image_pixflux',{"description":t,"width":w,"height":h,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
