import json,subprocess,time,os,shutil
from PIL import Image
J=json.load(open('art/pixellab-prefight2/jobs.json'));os.makedirs('art/pixellab-prefight2/raw',exist_ok=True)
ks=list(J);B=Image.new('RGB',(len(ks)*110,120),(60,62,76))
for i,k in enumerate(ks):
    out=f'art/pixellab-prefight2/raw/{k}_{len(J[k])-1}.png';O=f'/tmp/pf/{k}{len(J[k])}';os.makedirs(O,exist_ok=True)
    if not os.path.exists(out):
        for _ in range(30):
            r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":J[k][-1]}),'--save',O],capture_output=True,text=True)
            if 'completed' in r.stdout:break
            time.sleep(6)
        shutil.copy(O+'/get_image_0.png',out)
    im=Image.open(out).convert('RGBA');s=max(1,100//max(im.size));im=im.resize((im.width*s,im.height*s),Image.NEAREST);B.paste(im,(i*110+4,4),im)
B.save('/tmp/pf.png');print(ks)
