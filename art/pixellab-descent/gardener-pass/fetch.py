import os,sys,time,urllib.request,json
from PIL import Image
J=json.load(open('art/pixellab-descent/gardener-pass/jobs.json'))['attack']
for n in map(int,sys.argv[1:]):
    D=f'art/pixellab-descent/gardener-pass/raw/a{n}/';os.makedirs(D,exist_ok=True)
    for i in range(8):
        for t in range(8):
            try:
                d=urllib.request.urlopen(f'https://api.pixellab.ai/mcp/images/{J[n]["job"]}/download?index={i}',timeout=20).read()
                if d[:4]==b'\x89PNG':open(D+f'f{i}.png','wb').write(d);break
            except Exception:pass
            time.sleep(5)
    fr=[Image.open(D+f'f{i}.png').convert('RGBA') for i in range(8)]
    W=Image.new('RGB',(128*8,128),(40,50,50))
    for i,f in enumerate(fr):
        t=Image.new('RGBA',f.size,(40,50,50,255));t.alpha_composite(f);W.paste(t.convert('RGB').resize((128,128),Image.NEAREST),(i*128,0))
    W.save(f'/tmp/a{n}.png')
