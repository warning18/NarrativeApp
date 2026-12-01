"""Death recap vignette "the fall": cut paper 96x64, 1 gen per call. python3 art/pixellab-tower-set/fall/gen.py [seed]"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
CP="cut paper, shapes cut from black paper on cream paper, strong hard shadows, very simple bold flat shapes, flat colours of black, dark navy, cream, beige shadow and one deep red only, no text, no letters, no people, no animals, no creatures, exactly the objects named and nothing else, an extreme close-up, the objects very large and cropped by the frame edges so they fill the whole frame edge to edge, "
T2=CP+"mostly bright cream and beige with thick black outlines, a flight of five wide stone steps seen from the side going down to the right, the lowest two steps broken off and falling in pieces, a long red cloth hanging from the top step, plain cream background, only these objects"
T=CP+"mostly black and dark navy with red accents, a broken stone stair with its steps collapsing downward into a dark gap, and a torn red cloth trailing over the edge"
T3=CP+"mostly bright cream and beige with thick black outlines, a fallen black knight helmet lying on its side on a cracked stone floor, a snapped sword with a broken blade lying beside it, a small torn red cloth scrap under the helmet, only these objects, no stairs"
seed=int(sys.argv[1]) if len(sys.argv)>1 else 91;jf='art/pixellab-tower-set/fall/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
r=A.call('create_image_pixflux',{"description":(T3 if "3" in sys.argv[2:3] else (T2 if "2" in sys.argv[2:3] else T)),"width":96,"height":64,"no_background":False,"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
jobs.setdefault('fall',[]).append(A.field(r,'job_id'));print(jobs['fall'][-1]);json.dump(jobs,open(jf,'w'))
