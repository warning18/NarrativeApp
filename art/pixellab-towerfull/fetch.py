import json,subprocess,time,os,sys,shutil
J=json.load(open('art/pixellab-towerfull/jobs.json'))
for k in sys.argv[1:] or J:
    for n,j in enumerate(J[k]):
        out=f'art/pixellab-towerfull/raw/{k}_{n}.png'
        if os.path.exists(out):continue
        O=f'/tmp/tb_{k}_{n}'
        for _ in range(12):
            r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j}),'--save',O],capture_output=True,text=True)
            if 'completed' in r.stdout or 'failed' in r.stdout:break
            time.sleep(5)
        if os.path.exists(O+'/get_image_0.png'):shutil.copy(O+'/get_image_0.png',out)
        else:print(k,n,r.stdout[:200])
