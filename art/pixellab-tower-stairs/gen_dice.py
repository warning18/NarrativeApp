"""Dice floor plates, 180x100 (shown x2 = 360x200), the stone of each band's staircase seen from above, no weather. 1 gen each.
python3 art/pixellab-tower-stairs/gen_dice.py [ids] [seed]"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
sys.path.insert(0,'art/pixellab-tower-stairs')
from gen import pal_img,b64
STYLE="dark pixel art, ink look, a flat top-down view of a stone floor filling the whole frame edge to edge, empty, deep black joints between stones, cool blue-grey stone in a few flat tones, worn chipped stone with texture, light falling softly across it, no snow, no rain, no fog, no mist, no particles, no text, no people, no objects, "
T={'band1':"damp dark small round cobblestones, uneven and wet-looking, a faint warm torch glow in one corner, a few red-brown stains",
'band2':"large square grey flagstones in neat rows with a worn dark red carpet strip running through the middle, a few cracks and small broken stones, a pale shaft of window light across it",
'band3':"wide pale grey weathered stone slabs and steps, chipped edges, a few scattered small stones, bright pale sky light, a torn red cloth edge in one corner"}
jf='art/pixellab-tower-stairs/jobs_dice.json'
def main():
    jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else []
    seed=int(sys.argv[2]) if len(sys.argv)>2 else 71
    for k,t in T.items():
        if only and k not in only:continue
        r=A.call('create_image_pixflux',{"description":STYLE+t,"width":180,"height":100,"no_background":False,"view":"high top-down","color_image_base64":b64(pal_img()),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
