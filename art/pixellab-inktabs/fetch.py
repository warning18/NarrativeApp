import json,subprocess,sys,time,os,shutil
J=json.load(open('art/pixellab-inktabs/jobs.json'));os.makedirs('art/pixellab-inktabs/raw',exist_ok=True)
for k in (sys.argv[1:] or list(J)):
    n=len(J[k])-1;out=f'art/pixellab-inktabs/raw/{k}_{n}.png'
    if os.path.exists(out):continue
    O=f'/tmp/it/{k}{n}';os.makedirs(O,exist_ok=True)
    for _ in range(30):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":J[k][-1]}),'--save',O],capture_output=True,text=True)
        if 'completed' in r.stdout:break
        time.sleep(6)
    shutil.copy(O+'/get_image_0.png',out)
