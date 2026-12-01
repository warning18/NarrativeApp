"""Weather particle trial: single sprites with create_image_pixen (1 gen each). leaf1 was made by a first run that crashed on a name clash (job id recovered from the gallery).
python3 art/pixellab-particles/gen.py [ids] [seed]"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
B="pixel art game particle sprite, tiny, a clean bold silhouette with a thick near-black outline, flat colours, ink look, plain, no text, centred, "
P={
'leaf1':(20,20,B+"a single falling autumn maple leaf, orange with a red vein"),
'leaf2':(20,20,B+"a single falling autumn oak leaf, golden yellow and brown"),
'leaf3':(20,20,B+"a single falling autumn birch leaf, small, deep red and rust"),
'smoke':(32,32,B+"a round soft puff of grey smoke, three overlapping round clouds, pale grey and dark grey"),
'fog':(96,32,"pixel art, a soft horizontal wisp of fog, a long thin band of pale grey mist with a few lighter streaks, flat pixel tones of three pale greys, lineless, transparent edges, no outline, no text"),
'ember':(16,16,B+"a glowing ember spark, a small orange diamond with a bright yellow core"),
'snow':(32,32,B+"three small snowflakes of different sizes, white and pale blue"),
'petal':(16,16,B+"a single pink cherry blossom petal"),
'sakura2':(16,16,B+"a single falling sakura cherry blossom petal with a small notch at the tip, pale pink"),
'sakura3':(16,16,B+"a single falling cherry blossom petal, curled, soft pink with a slightly darker pink edge"),
'blossom':(16,16,B+"a small five-petal cherry blossom flower seen from above, pale pink petals, a tiny dark pink centre with a few yellow dots"),
'rain':(24,24,B+"a thin blue raindrop falling streak above a tiny splash ring, pale blue and white"),
}

L={
'a_ginkgo':(20,20,B+"a single autumn ginkgo leaf, a golden yellow fan shape with a thin stem"),
'a_elm':(20,20,B+"a single autumn elm leaf, long oval with a pointed tip and a toothed edge, brown and orange"),
'a_willow':(20,20,B+"a single long thin willow leaf, narrow and pointed, yellow green and ochre"),
'a_aspen':(16,16,B+"a single small round aspen leaf, bright yellow with a short stem"),
'a_curled':(16,16,B+"a single dry curled brown autumn leaf, shrivelled, dark brown and tan"),
's_fresh':(16,16,B+"a single fresh spring green leaf, bright green with a light vein"),
's_pair':(20,20,B+"a small cluster of two fresh green leaves on one short twig"),
's_samara':(16,16,B+"a single maple samara seed, a seed with one papery wing, pale green and tan"),
'w_holly':(20,20,B+"a single dry holly-like leaf with spiky points, dark green and brown"),
'w_pine':(20,20,B+"a short pine needle twig with a few long thin needles, dark green and brown"),
}
P.update(L)
jf='art/pixellab-particles/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
def main():
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else []
    seed=int(sys.argv[2]) if len(sys.argv)>2 else 101
    for k,(w,h,t) in P.items():
        if only and k not in only:continue
        if k=='leaf1' and 'leaf1' in jobs:continue
        nb=k!='fog'
        r=A.call('create_image_pixen',{"description":t,"width":w,"height":h,"no_background":nb,"outline":"single color black outline" if nb else "lineless","detail":"low detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
