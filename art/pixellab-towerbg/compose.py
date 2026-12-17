"""Stage composite: fire x122, seated hero x68, foe banner zone, two fight crops. python3 art/pixellab-towerbg/compose.py out.png plate1 plate2 ... (names in raw/ without .png)"""
import sys,glob
from PIL import Image,ImageDraw,ImageFont
R='art/pixellab-towerbg/raw/'
f=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12)
bon=Image.open('art/pixellab-bonfire/final/bonfire_still.png').convert('RGBA');bb=bon.getbbox()
seat=Image.open(sorted(glob.glob('art/handoff/hero-seated/*_seated_east.png'))[0]).convert('RGBA');sb=seat.getbbox()
def one(bg):
    P=Image.open(R+bg+'.png').convert('RGBA');P.alpha_composite(bon,(122-32,301-bb[3]));P.alpha_composite(seat,(68-32,301-sb[3]));return P
def board(out,names):
    B=Image.new('RGB',(len(names)*560,400),(21,29,40));d=ImageDraw.Draw(B)
    for c,n in enumerate(names):
        x=c*560;P=one(n);ov=Image.new('RGBA',P.size,(0,0,0,0));od=ImageDraw.Draw(ov);od.rectangle((137,236,179,305),outline=(231,225,205,255));od.line((0,301,179,301),fill=(231,225,205,120))
        Q=P.copy();Q.alpha_composite(ov);d.text((x+6,2),n,font=f,fill=(231,225,205));B.paste(Q.convert('RGB'),(x+6,20))
        B.paste(P.crop((0,100,180,190)).resize((360,180),Image.NEAREST).convert('RGB'),(x+196,20));d.text((x+196,202),'foe panel: scene middle (2:1)',font=f,fill=(168,181,178))
        B.paste(P.crop((0,215,180,305)).resize((360,180),Image.NEAREST).convert('RGB'),(x+196,218))
    B.save(out)
if __name__=='__main__':board(sys.argv[1],sys.argv[2:])
