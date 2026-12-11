import json,subprocess,time,os,shutil
from PIL import Image
J=json.load(open('art/pixellab-diefaces/jobs.json'))
B=Image.new('RGB',(4*270,270),(30,32,44))
for i,k in enumerate(J):
    out=f'art/pixellab-diefaces/raw/{k}_{len(J[k])-1}.png';O=f'/tmp/df/{k}{len(J[k])}';os.makedirs(O,exist_ok=True)
    if not os.path.exists(out):
        for _ in range(30):
            r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":J[k][-1]}),'--save',O],capture_output=True,text=True)
            if 'completed' in r.stdout:break
            time.sleep(6)
        shutil.copy(O+'/get_image_0.png',out)
    im=Image.open(out).convert('RGBA');im=im.resize((256,256),Image.NEAREST);B.paste(im,(i*270+6,6),im)
B.save('/tmp/df.png');print({k:len(v) for k,v in J.items()})
