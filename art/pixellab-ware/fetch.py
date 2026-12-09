import json,subprocess,time,os,shutil
from PIL import Image
J=json.load(open('art/pixellab-ware/jobs.json'));os.makedirs('art/pixellab-ware/raw',exist_ok=True)
B=Image.new('RGB',(5*200,200),(30,32,44))
for i,(k,v) in enumerate(J.items()):
    out=f'art/pixellab-ware/raw/{k}_{len(v)-1}.png';O=f'/tmp/ww/{k}{len(v)}';os.makedirs(O,exist_ok=True)
    if not os.path.exists(out):
        for _ in range(30):
            r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":v[-1]}),'--save',O],capture_output=True,text=True)
            if 'completed' in r.stdout:break
            time.sleep(6)
        shutil.copy(O+'/get_image_0.png',out)
    im=Image.open(out).convert('RGBA').resize((192,192),Image.NEAREST);B.paste(im,(i*200+4,4),im)
B.save('/tmp/ware.png')
