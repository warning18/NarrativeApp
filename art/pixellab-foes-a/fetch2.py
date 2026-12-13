import json,subprocess,time,os,sys,shutil
J=json.load(open('art/pixellab-foes-a/jobs.json'))
for k in sys.argv[1:]:
    j=J[k][-1];O='/tmp/fa2_'+k;n=len(J[k])-1
    for _ in range(12):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j}),'--save',O],capture_output=True,text=True)
        if 'completed' in r.stdout or 'failed' in r.stdout:break
        time.sleep(5)
    if os.path.exists(O+'/get_image_0.png'):shutil.copy(O+'/get_image_0.png',f'art/pixellab-foes-a/raw/{k}_{n}.png');os.remove(O+'/get_image_0.png')
    else:print(k,r.stdout[:200])
