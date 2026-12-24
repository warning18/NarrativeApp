import json,sys,time,urllib.request
from PIL import Image
J=json.load(open('art/pixellab-costume/jobs.json'))
tag=sys.argv[1]
items=[(k,i) for k in J for i in range(len(J[k]))] if tag=='all' else [(a.split(':')[0],int(a.split(':')[1])) for a in sys.argv[1:]]
for k,i in items:
    p=f'art/pixellab-costume/raw/{k}_{i}.png'
    import os
    if os.path.exists(p):continue
    for t in range(10):
        try:
            d=urllib.request.urlopen(f'https://api.pixellab.ai/mcp/images/{J[k][i]["job"]}/download?index=0',timeout=20).read()
            if d[:4]==b'\x89PNG':open(p,'wb').write(d);break
        except Exception:pass
        time.sleep(6)
