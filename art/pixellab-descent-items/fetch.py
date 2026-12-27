import json,time,urllib.request,os,sys
from PIL import Image
J=json.load(open('art/pixellab-descent-items/jobs.json')); time.sleep(int(sys.argv[1]) if len(sys.argv)>1 else 35)
ps={}
for k,l in J.items():
    for n,j in enumerate(l):
        p=f"art/pixellab-descent-items/raw/{k}_{n}_s{j['seed']}.png"
        if not os.path.exists(p):
            for _ in range(10):
                try: open(p,'wb').write(urllib.request.urlopen(f"https://api.pixellab.ai/mcp/images/{j['job']}/download?index=0",timeout=30).read());break
                except Exception: time.sleep(8)
        ps.setdefault(k,[]).append(p)
NB={'helm':['helm_iron_cap','helm_last_watch','sovereign_crown'],'boots':['boots_worn_leather','boots_iron_shod','boots_tearwalker']}
W=Image.new('RGBA',(8*108,2*120),(48,56,70,255))
for r,k in enumerate(('helm','boots')):
    for c,n in enumerate(NB[k]): W.alpha_composite(Image.open(f'/tmp/it/assets/icons/items/{n}.png').convert('RGBA').resize((96,96),Image.NEAREST),(c*108+4,r*120+4))
    for c,p in enumerate(ps.get(k,[])[:5]): W.alpha_composite(Image.open(p).convert('RGBA').resize((96,96),Image.NEAREST),((3+c)*108+16,r*120+4))
W.convert('RGB').save('/tmp/ditems.png')
