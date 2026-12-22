import json,subprocess,time,os,shutil
J=json.load(open('art/pixellab-panels/jobs.json'))
for n,j in enumerate(J):
    out=f"art/pixellab-panels/raw/{n}_{j['key']}_{j['seed']}.png"
    if os.path.exists(out):continue
    O=f'/tmp/pn{n}'
    for _ in range(12):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j['job']}),'--save',O],capture_output=True,text=True,timeout=90)
        if 'completed' in r.stdout or 'failed' in r.stdout:break
        time.sleep(6)
    if os.path.exists(O+'/get_image_0.png'):shutil.copy(O+'/get_image_0.png',out)
    else:print(n,r.stdout[:200])
