"""Tower pouch emblems, cut-paper tarot style, 96x64. python3 art/pixellab-cutpaper/tarot/pouch/gen.py [ids] [seed]"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
CP="cut paper, shapes cut from black paper on cream paper, layered paper, strong hard shadows, very simple bold shapes, very few details, flat colours of black, dark navy, cream, beige shadow and one deep red only, no text, no letters, no people, no animals, a single clear subject in the middle, "
P={
'clan':CP+"a tall red clan banner on a pole with a pointed swallowtail end, a few wrapped gifts and a small sack at its foot",
'clan2':CP+"an extreme close-up, only a huge red banner hanging from a short black pole with a swallowtail end and a black emblem, and below it two wrapped parcels tied with string, on a plain cream background, no trees, no forest, no landscape",
'clan3':CP+"indoors in a stone hall, a tall red heraldic banner with a black emblem hanging flat against a plain cream stone wall, and below it a small wooden chest and two wrapped parcels on the floor, only these objects",
'training':CP+"a flat grey whetstone with a short dagger lying across it, a few sparks, a folded cloth beside it",
}
only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else []
seed=int(sys.argv[2]) if len(sys.argv)>2 else 81;jf='art/pixellab-cutpaper/tarot/pouch/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
if __name__=='__main__':
    for k in (only or list(P)):
        r=A.call('create_image_pixflux',{"description":P[k],"width":96,"height":64,"no_background":False,"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
