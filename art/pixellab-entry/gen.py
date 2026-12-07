"""Tower entry: the still (the hero before the tower door at night in the snow), 180x320, the Tower's 17 ink colours forced. python3 art/pixellab-entry/gen.py [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in '090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9 411D31 752438 A53030 C9C2A6 E7E1CD 28283A 8B9BA0'.split()]
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def pal_img():
    im=Image.new('RGB',(len(PAL),1))
    for i,c in enumerate(PAL):im.putpixel((i,0),c)
    return im.resize((len(PAL)*8,8),Image.NEAREST)
STILL="dark pixel art game scene, ink look, deep black shadows, a cold night with falling snow, the base of an ancient dark stone tower seen straight from the front, a huge closed double door of dark wood with iron bands in the upper middle of the picture, two torn red banners hanging on the walls beside it, a small lone hero in a cloak seen from behind standing in the snow at the foot of the door, snow on the ground, the lower half of the picture calm and plain dark snow, no text"
def main():
    seed=int(sys.argv[1]) if len(sys.argv)>1 else 1301
    r=A.call('create_image_pixflux',{"description":STILL,"width":180,"height":320,"no_background":False,"color_image_base64":b64(pal_img()),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
    jf='art/pixellab-entry/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    jobs.setdefault('still',[]).append(A.field(r,'job_id'));json.dump(jobs,open(jf,'w'));print(jobs['still'][-1])
if __name__=='__main__':main()
