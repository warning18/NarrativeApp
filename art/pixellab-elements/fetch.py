import json,subprocess,time,os,sys,shutil
J=json.load(open('art/pixellab-elements/jobs.json'))
for key in sys.argv[2:]:
    suf=sys.argv[1];j=J[key+'_'+suf][-1];O=f'/tmp/el_{key}_{suf}';os.makedirs(O,exist_ok=True)
    for _ in range(30):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j}),'--save',O],capture_output=True,text=True)
        if 'completed' in r.stdout:break
        time.sleep(8)
    if suf=='still':shutil.copy(O+'/get_image_0.png',f'art/pixellab-elements/raw/{key}_still.png')
    else:
        d=f'art/pixellab-elements/raw/{key}_anim';os.makedirs(d,exist_ok=True)
        for i in range(9):subprocess.run(['curl','-sS','-o',f'{d}/f{i}.png',f'https://api.pixellab.ai/mcp/images/{j}/download?index={i}'])
