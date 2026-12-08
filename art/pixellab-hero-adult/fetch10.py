"""Fetch the last job of each id (retries until ready). python3 art/pixellab-hero-adult/fetch.py jobs_void.json prefix [ids]"""
import json,subprocess,sys,time,os
jf,pre=sys.argv[1],sys.argv[2];only=sys.argv[3].split(',') if len(sys.argv)>3 else None
j=json.load(open(jf))
for k,v in j.items():
    if only and k not in only:continue
    n=len(v)-1;out=f'art/pixellab-hero-adult/raw10/{pre}{k}_{n}'
    for _ in range(30):
        if os.path.exists(out+'/get_image_0.png'):break
        subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":v[-1]}),'--save',out],capture_output=True);time.sleep(6)
    print(k,n,os.path.exists(out+'/get_image_0.png'))
