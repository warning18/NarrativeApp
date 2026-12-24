import json,time,urllib.request,sys
from PIL import Image,ImageDraw,ImageFont
J=json.load(open('art/pixellab-descent-fronts/jobs.json'))
time.sleep(int(sys.argv[1]) if len(sys.argv)>1 else 35)
got=[]
for k,l in J.items():
    for n,j in enumerate(l):
        p=f"art/pixellab-descent-fronts/raw/{k}_{n}_s{j['seed']}_st{j['strength']}.png"
        import os
        if not os.path.exists(p):
            for _ in range(12):
                try: open(p,'wb').write(urllib.request.urlopen(f"https://api.pixellab.ai/mcp/images/{j['job']}/download?index=0",timeout=30).read());break
                except Exception: time.sleep(8)
        got.append((k,p))
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',10)
rows=[(k,[q for kk,q in got if kk==k]) for k in J]
W=Image.new('RGB',(7*150,3*165),(40,52,66));d=ImageDraw.Draw(W)
for r,(k,ps) in enumerate(rows):
    old=Image.open(f'/tmp/mainassets/assets/visuals/descent/foes/descent_{k}_south.png').convert('RGBA')
    for c,p in enumerate([None]+ps[-6:]):
        im=old if p is None else Image.open(p).convert('RGBA')
        im=im.resize((im.width*3,im.height*3),Image.NEAREST); W.paste(im,(c*150+2,r*165+14),im); d.text((c*150+2,r*165+1),'old' if p is None else p.split('/')[-1][:22],font=F,fill=(255,230,180))
W.save('/tmp/dfront.png')
