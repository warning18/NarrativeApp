import json,time,urllib.request,os,sys
from PIL import Image,ImageDraw,ImageFont
J=json.load(open('art/pixellab-dummy/jobs.json')); time.sleep(int(sys.argv[1]))
ps=[]
for k,l in J.items():
    for n,j in enumerate(l):
        p=f"art/pixellab-dummy/raw/{k}{n}_s{j['seed']}.png"
        if not os.path.exists(p):
            for _ in range(12):
                try: open(p,'wb').write(urllib.request.urlopen(f"https://api.pixellab.ai/mcp/images/{j['job']}/download?index=0",timeout=30).read());break
                except Exception: time.sleep(8)
        ps.append(p)
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',10)
refs=['art/handoff/foes-front/street_bandit_south.png','assets/visuals/hero_north/warrior.png']+ps
W=Image.new('RGBA',(len(refs)*110,170),(30,40,52,255));d=ImageDraw.Draw(W)
for i,p in enumerate(refs):
    im=Image.open(p).convert('RGBA'); W.alpha_composite(im.resize((96,96),Image.NEAREST),(i*110+6,16)); W.alpha_composite(im,(i*110+30,125)); d.text((i*110+6,2),p.split('/')[-1][:16],font=F,fill=(255,230,180,255))
W.convert('RGB').save('/tmp/dummy.png')
