import json,subprocess,time,os,shutil,sys
from PIL import Image,ImageDraw
J=json.load(open('art/pixellab-banners/jobs.json'));os.makedirs('art/pixellab-banners/raw',exist_ok=True)
B=Image.new('RGB',(5*150,2*220),(30,32,44));d=ImageDraw.Draw(B)
for i,(k,v) in enumerate(J.items()):
    out=f'art/pixellab-banners/raw/{k}_{len(v)-1}.png';O=f'/tmp/bn/{k}{len(v)}';os.makedirs(O,exist_ok=True)
    if not os.path.exists(out):
        for _ in range(30):
            r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":v[-1]}),'--save',O],capture_output=True,text=True)
            if 'completed' in r.stdout:break
            time.sleep(6)
        shutil.copy(O+'/get_image_0.png',out)
    im=Image.open(out).convert('RGBA');im=im.resize((im.width*2,im.height*2),Image.NEAREST);B.paste(im,((i%5)*150+10,(i//5)*220+18),im);d.text(((i%5)*150+10,(i//5)*220+2),k,fill='white')
B.save('/tmp/banners.png')
