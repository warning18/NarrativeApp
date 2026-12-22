import json,subprocess,time,os,shutil
J=json.load(open('art/pixellab-descent-foes/beast_jobs.json'));os.makedirs('art/pixellab-descent-foes/raw_beasts',exist_ok=True)
for k,L in J.items():
    for n,j in enumerate(L):
        out=f'art/pixellab-descent-foes/raw_beasts/{k}_{n}.png'
        if os.path.exists(out):continue
        O=f'/tmp/bs_{k}{n}'
        for _ in range(10):
            r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j['job']}),'--save',O],capture_output=True,text=True,timeout=90)
            if 'completed' in r.stdout or 'failed' in r.stdout:break
            time.sleep(6)
        if os.path.exists(O+'/get_image_0.png'):shutil.copy(O+'/get_image_0.png',out)
        else:print(k,n,r.stdout[:150])
