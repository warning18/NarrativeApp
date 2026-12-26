import json,time,urllib.request,os,sys
J=json.load(open('art/pixellab-lights/jobs.json')); time.sleep(int(sys.argv[1]) if len(sys.argv)>1 else 35)
for k,l in J.items():
    for n,j in enumerate(l):
        p=f"art/pixellab-lights/raw/{k}{n}_s{j['seed']}_st{j.get('strength','')}.png"
        if not os.path.exists(p):
            for _ in range(12):
                try: open(p,'wb').write(urllib.request.urlopen(f"https://api.pixellab.ai/mcp/images/{j['job']}/download?index=0",timeout=30).read());break
                except Exception: time.sleep(8)
        print(p)
