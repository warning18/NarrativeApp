"""Rule card pictures in the cut-paper tarot style, 96x64, create_image_pixflux, 1 gen each: python3 art/pixellab-cutpaper/tarot/rare/gen.py [ids] [seed]"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
CP="cut paper, shapes cut from black paper on cream paper, strong hard shadows, very simple bold flat shapes, flat colours of black, dark navy, cream, beige shadow and one deep red only, no text, no letters, no people, no animals, exactly the objects named and nothing else, an extreme close-up, the objects very large and cropped by the frame edges so they fill the whole frame edge to edge, "
P={
'overflow':CP+"a big round glass flask, black outline, filled with deep red liquid that overflows and spills over its lip with red drops running down the side",
'spare_die':CP+"two black dice with cream pips, one lying flat and the other tipped over on its corner, one red pip",
'grudge':CP+"a tally of four upright black strokes with one long red stroke struck diagonally through all four, on plain cream",
'hexborn':CP+"a big round cracked coin, a cream disc with a thick black rim and a jagged black crack across it and a red five-pointed star in the middle",
'spare_die2':CP+"two black cube dice seen from above at an angle, each top face has big round cream pips, one die flat and one tilted on its corner, plain cream background",
'grudge2':CP+"four short upright black vertical bars side by side and one long thin red diagonal line slashing across all of them from the lower left to the upper right, plain cream background",
'hexborn2':CP+"a plain round coin, a cream disc with one thick black rim, a single thin black crack across it, and a big solid red five-pointed star in the middle, plain cream background, nothing else",
'fuse':CP+"two big overlapping rings, one black and one dark navy, linked together like chain links, with a small red glow where they overlap",
'rule':CP+"a red diamond-shaped emblem with a thick black border, a smaller diamond inside, and a black dot in the middle, like a heraldic seal",
}
jf='art/pixellab-cutpaper/tarot/rare/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
def main():
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(P)
    seed=int(sys.argv[2]) if len(sys.argv)>2 else 151
    for k in only:
        r=A.call('create_image_pixflux',{"description":P[k],"width":96,"height":64,"no_background":False,"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
