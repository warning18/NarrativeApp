import json,time,urllib.request,os,sys
from PIL import Image
J=json.load(open('art/pixellab-cards-boosters/jobsC.json')); time.sleep(int(sys.argv[1]) if len(sys.argv)>1 else 35)
ps=[]
for k,l in J.items():
    for n,j in enumerate(l):
        p=f"art/pixellab-cards-boosters/rawC/{k}_{n}_s{j['seed']}.png"
        if not os.path.exists(p):
            for _ in range(10):
                try: open(p,'wb').write(urllib.request.urlopen(f"https://api.pixellab.ai/mcp/images/{j['job']}/download?index=0",timeout=30).read());break
                except Exception: time.sleep(8)
        ps.append(p)
ps=[q for q in ps if '/G_' in q][-6:]
W=Image.new('RGBA',(len(ps)*440,700),(52,60,76,255))
for i,p in enumerate(ps): im=Image.open(p).convert('RGBA'); W.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(i*440+4,4))
W.convert('RGB').save('/tmp/gC.png'); print(ps)
