"""Family C pieces. python3 gen.py <corner|edge> <seed>   (1 gen each, Apollo forced palette)"""
import sys,json,os,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed=sys.argv[1],int(sys.argv[2])
B="16-bit pixel art UI frame piece, dark carved stone blocks, near-black ink outline, flat colour clusters, few tones, cool grey-blue stone, a thin ember red inlaid line, no text, no background, "
D={'corner':(32,32,B+"the top-left corner of a rectangular panel frame: a carved stone corner block with a small rivet-like boss and a notch, the frame band running right and down from it"),
'edge':(64,16,B+"a straight horizontal band of a panel frame: a row of dark stone blocks with a thin ember red line along its inner edge, seamless, repeating")}
w,h,d=D[k]
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":d,"width":w,"height":h,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"flat shading","detail":"medium detail","seed":seed})
jf='art/pixellab-popups/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
