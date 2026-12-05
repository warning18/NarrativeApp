"""Tattoo tiles for the clan pouch card backs: 4 tiles at 16 px and 2 sak-yant motifs at 28 px (pixen), palette cream/ink/grey, 1 gen each. python3 art/pixellab-tattoo/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in 'E7D5B3 D7B594 394A50 151D28'.split()]
B="pixel art tattoo pattern, dark black ink on a flat cream background, crisp one pixel lines, flat, no shading, no colour, "
S={
'band':(16,B+"a seamless horizontal tileable band in Polynesian Samoan tatau style: a row of black triangle teeth above a wavy line, repeating"),
'corner':(16,B+"a square corner piece of a Polynesian tattoo border: a right angle line with black triangle teeth along it"),
'cap':(16,B+"the end cap of a Polynesian tattoo band: a single black spearhead shape pointing right with a small zigzag"),
'spine':(16,B+"a narrow vertical centre line of a Polynesian tattoo: stacked black diamonds and chevrons, centred"),
'yantra1':(28,B+"a Thai sak yant tattoo yantra: a square frame with small dots and script-like strokes and a small lotus in the middle"),
'yantra2':(28,B+"a Thai sak yant tattoo yantra: a circle frame with small dots and crossing script-like strokes inside"),
}
S['yantra1']=(28,B+"a Thai sak yant tattoo: bold black square frame, rows of dots along the edge, a lotus flower in the middle, bold thick black lines, high contrast, cream background")
S['yantra2']=(28,B+"a Thai sak yant tattoo: a bold black circle frame with a ring of dots, crossing script-like strokes and a small star in the middle, bold thick black lines, high contrast, cream background")
def pal64():
    im=Image.new('RGB',(len(PAL),1))
    for i,c in enumerate(PAL):im.putpixel((i,0),c)
    b=io.BytesIO();im.resize((len(PAL)*8,8),Image.NEAREST).save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def main():
    jf='art/pixellab-tattoo/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 501
    for k in only:
        sz,t=S[k]
        r=A.call('create_image_pixen',{"description":t,"width":sz,"height":sz,"no_background":False,"outline":"lineless","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
