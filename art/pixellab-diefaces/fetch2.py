import json,subprocess,time,os,shutil,sys
J=json.load(open('art/pixellab-diefaces/jobs2.json'))
for k in sys.argv[1:] or J:
    out=f'art/pixellab-diefaces/raw/{k}_f.png';O=f'/tmp/df2/{k}';os.makedirs(O,exist_ok=True)
    if os.path.exists(out):continue
    for _ in range(12):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":J[k][-1]}),'--save',O],capture_output=True,text=True)
        if 'completed' in r.stdout or 'failed' in r.stdout:break
        time.sleep(5)
    if os.path.exists(O+'/get_image_0.png'):shutil.copy(O+'/get_image_0.png',out)
    else:print(k,r.stdout[:200])
