import json,subprocess,time,os,sys,shutil
J=json.load(open('art/pixellab-skillicons/jobs.json'))
for k in sys.argv[1:] or J:
    n=len(J[k])-1;out=f'art/pixellab-skillicons/raw/{k}_{n}.png'
    if os.path.exists(out):continue
    O='/tmp/si_'+k
    for _ in range(12):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":J[k][-1]}),'--save',O],capture_output=True,text=True)
        if 'completed' in r.stdout or 'failed' in r.stdout:break
        time.sleep(5)
    if os.path.exists(O+'/get_image_0.png'):shutil.copy(O+'/get_image_0.png',out);os.remove(O+'/get_image_0.png')
    else:print(k,r.stdout[:200])
