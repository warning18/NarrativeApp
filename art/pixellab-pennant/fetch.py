import json,subprocess,time,os,sys
J=json.load(open('art/pixellab-pennant/jobs.json'));k=sys.argv[1];j=J[k][-1];O='/tmp/pen_'+k;os.makedirs(O,exist_ok=True)
for _ in range(30):
    r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j}),'--save',O],capture_output=True,text=True)
    if 'completed' in r.stdout:break
    time.sleep(8)
if k=='still':
    import shutil;shutil.copy(O+'/get_image_0.png','art/pixellab-pennant/raw/still.png')
else:
    d='art/pixellab-pennant/raw/anim';os.makedirs(d,exist_ok=True)
    for i in range(9):
        subprocess.run(['curl','-sS','-o',f'{d}/f{i}.png',f'https://api.pixellab.ai/mcp/images/{j}/download?index={i}'])
print(r.stdout[:200])
