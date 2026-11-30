import json,subprocess,time,sys
jf,tag=sys.argv[1],sys.argv[2]
for k,v in json.load(open(jf)).items():
    if len(sys.argv)>3 and k not in sys.argv[3].split(','):continue
    for _ in range(60):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":v[-1]}),'--save',f'art/pixellab-tower-stairs/raw/{tag}_{k}'],capture_output=True,text=True).stdout
        if 'status: completed' in r:break
        time.sleep(4)
    print(k,'completed' in r)
