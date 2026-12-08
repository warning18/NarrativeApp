"""python3 art/pixellab-headidle/fetch.py [keys]: fetch the last job per key (all 9 frames)"""
import json,subprocess,sys,time,os
J=json.load(open('art/pixellab-headidle/jobs.json'))
for k in (sys.argv[1:] or list(J)):
    j=J[k][-1];O=f'art/pixellab-headidle/raw/{k}_{len(J[k])-1}';os.makedirs(O,exist_ok=True)
    for _ in range(30):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j}),'--save',O],capture_output=True,text=True)
        if 'completed' in r.stdout:break
        time.sleep(8)
    for i in range(9):
        f=f'{O}/f{i}.png'
        if not os.path.exists(f) or os.path.getsize(f)<100:subprocess.run(['curl','-sS','-o',f,f'https://api.pixellab.ai/mcp/images/{j}/download?index={i}'])
    print(k,O)
