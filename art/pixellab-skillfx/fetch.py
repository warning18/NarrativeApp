"""python3 art/pixellab-skillfx/fetch.py <jobkey> ... : fetch the last job of each key (retry until ready), all frames of animations"""
import json,subprocess,sys,time,os
J=json.load(open('art/pixellab-skillfx/jobs.json'))
for k in sys.argv[1:]:
    j=J[k][-1];O=f'art/pixellab-skillfx/raw/{k}_{len(J[k])-1}';os.makedirs(O,exist_ok=True)
    for _ in range(30):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j}),'--save',O],capture_output=True,text=True)
        if 'completed' in r.stdout:break
        time.sleep(8)
    n=9 if k.endswith('_anim') else 1
    if k.endswith('_anim'):
        for i in range(n):subprocess.run(['curl','-sS','-o',f'{O}/f{i}.png',f'https://api.pixellab.ai/mcp/images/{j}/download?index={i}'])
    print(k,O)
