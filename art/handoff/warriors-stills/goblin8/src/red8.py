import numpy as np
from PIL import Image
from collections import Counter
dirs=['south','south-east','east','north-east','north','north-west','west','south-west']
X0,Y0,X1,Y1=14,7,48,54; TW,TH=27,38
def reduce(a):
    H,W=a.shape[:2]; out=np.zeros((TH,TW,4),np.uint8)
    for j in range(TH):
        for i in range(TW):
            y0,y1=j*H/TH,(j+1)*H/TH; x0,x1=i*W/TW,(i+1)*W/TW
            c=Counter()
            for y in range(int(y0),min(H,int(np.ceil(y1)))):
                for x in range(int(x0),min(W,int(np.ceil(x1)))):
                    w=(min(y+1,y1)-max(y,y0))*(min(x+1,x1)-max(x,x0))
                    p=tuple(int(v) for v in a[y,x])
                    if p[3]==0: c[(0,0,0,0)]+=w; continue
                    lum=p[0]+p[1]+p[2]; b=1.25 if lum<80 else 1.0
                    if lum>500: b=1.6
                    if p[:3] in [(222,158,65),(115,190,211),(79,143,186),(190,119,43)]: b=1.8
                    c[p]+=w*b
            out[j,i]=c.most_common(1)[0][0]
    return Image.fromarray(out)
res={}
for n in dirs:
    im=Image.open(f'/tmp/g8/{n}_64.png').convert('RGBA').crop((X0,Y0,X1,Y1))
    r=reduce(np.array(im)); res[n]=r
    c=Image.new('RGBA',(48,48),(0,0,0,0)); c.alpha_composite(r,(10,47-TH+0+0)); c.save(f'/tmp/g8/{n}_38_48.png')
    print(n,r.getbbox())
S=7
sheet=Image.new('RGB',(48*S*4,48*S*2+10),(48,46,60))
for i,n in enumerate(dirs):
    c=Image.open(f'/tmp/g8/{n}_38_48.png'); b=Image.new('RGBA',c.size,(48,46,60,255)); b.alpha_composite(c)
    sheet.paste(b.convert('RGB').resize((48*S,48*S),Image.NEAREST),((i%4)*48*S,(i//4)*(48*S+5)))
sheet.save('/tmp/g8/sheet38.png')
