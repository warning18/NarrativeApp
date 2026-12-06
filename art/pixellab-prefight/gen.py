"""Tower pre-fight screen art: doctrine, ground and mana icons (16 px pixen) and a versus medallion (32 px pixen), 1 gen each. python3 art/pixellab-prefight/gen.py [ids] [seed]"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
NB="pixel art game icon, a bold simple silhouette with a thick near-black outline, flat colours, ink look, muted dark colours, one clear object filling the frame, no text, centred, "
S={
'doctrine':(16,NB+"a small war banner on a short pole, deep red cloth with a gold edge"),
'ground':(16,NB+"a patch of rocky dusty ground, a few grey stones and brown dust"),
'mana':(16,NB+"a faceted blue gem, deep blue with a small pale highlight"),
'versus':(28,NB+"a round dark medallion with two crossed steel swords in the middle, a thin gold rim"),
}
S['ground']=(16,NB+"a few grey stones lying on flat brown dusty ground, only stones and dust, no creature, no figure, no person")
S['doctrine']=(16,NB+"a single red war banner flag hanging from a straight pole, nothing else, no ground, no creature")
def main():
    jf='art/pixellab-prefight/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 1001
    for k in only:
        sz,t=S[k]
        r=A.call('create_image_pixen',{"description":t,"width":sz,"height":sz,"no_background":True,"outline":"single color black outline","detail":"low detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
