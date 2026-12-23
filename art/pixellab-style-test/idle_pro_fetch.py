import json,subprocess,os,sys,time
J=json.load(open('art/pixellab-style-test/idle_jobs.json'))
for key in sys.argv[1:] or J:
    for n,e in enumerate(J[key]):
        d=f'art/pixellab-style-test/idle_raw/{key}_{n}';os.makedirs(d,exist_ok=True)
        for i in range(8):
            p=f'{d}/f{i}.png'
            if not os.path.exists(p) or os.path.getsize(p)<100:
                for _ in range(10):
                    subprocess.run(['curl','-sS','-m','30','-o',p,f'https://api.pixellab.ai/mcp/images/{e["job"]}/download?index={i}'])
                    if os.path.getsize(p)>200 and open(p,'rb').read(4)==b'\x89PNG':break
                    time.sleep(8)
        print(key,n,len(os.listdir(d)))
