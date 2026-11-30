"""Tower fight backgrounds v2: one staircase per band, no weather painted in. 1 gen each at 180x320 (shown x2).
python3 art/pixellab-tower-stairs/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
PAL=[(9,10,20),(16,20,31),(21,29,40),(32,46,55),(57,74,80),(87,114,119),(129,151,150),(168,181,178),(199,207,204),(235,237,233),(65,29,49),(117,36,56),(165,48,48)]
def pal_img():
    im=Image.new('RGB',(len(PAL),1))
    for i,c in enumerate(PAL):im.putpixel((i,0),c)
    return im.resize((len(PAL)*8,8),Image.NEAREST)
STYLE="dark pixel art game background, ink look, deep black shadows, cool blue-grey stone in a few flat tones, one deep red banner as the only spot colour, clean and calm, no snow, no rain, no fog, no mist, no smoke, no particles, no wind streaks, no text, no people, "
S={
'band1':"inside a damp narrow round tower, a tight spiral stone staircase winding up the wall, wet dark stone, small torch light, low and cramped",
'band1b':"a view from the inside of a narrow stone stairwell, the camera on the floor looking along a spiral staircase that winds up the inner wall, stone walls filling both sides, a single wall torch, the stairs climbing away into darkness above, not seen from outside",
'band3b':"a wide straight stone staircase climbing up toward the top of the screen, low stone parapet walls along both sides, open air, a large plain pale sky, no tower, no building",
'band2':"inside a wide stone hall, a broad stone staircase rising between tall stone arches and thick columns, tall windows with plain light",
'band3':"an open stone staircase near the top of the tower, wide steps climbing between low battlements, a plain pale empty sky behind, no clouds",
}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def main():
    jf='art/pixellab-tower-stairs/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else []
    seed=int(sys.argv[2]) if len(sys.argv)>2 else 61
    for k,t in S.items():
        if only and k not in only:continue
        r=A.call('create_image_pixflux',{"description":STYLE+t,"width":180,"height":320,"no_background":False,"view":"side","color_image_base64":b64(pal_img()),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
