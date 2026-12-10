import json,subprocess,time,os,shutil,sys
from PIL import Image,ImageDraw
suf=sys.argv[1];J=json.load(open('art/pixellab-showpieces/jobs.json'));ks=[k[:-len(suf)-1] for k in J if k.endswith('_'+suf)]
for k in ks:
    j=J[k+'_'+suf][-1];O=f'/tmp/shw/{k}_{suf}';os.makedirs(O,exist_ok=True)
    for _ in range(30):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j}),'--save',O],capture_output=True,text=True)
        if 'completed' in r.stdout:break
        time.sleep(8)
    if suf=='still':shutil.copy(O+'/get_image_0.png',f'art/pixellab-showpieces/raw/{k}_still.png')
    else:
        d=f'art/pixellab-showpieces/raw/{k}_anim';os.makedirs(d,exist_ok=True)
        for i in range(9):
            if not os.path.exists(f'{d}/f{i}.png') or os.path.getsize(f'{d}/f{i}.png')<100:subprocess.run(['curl','-sS','-o',f'{d}/f{i}.png',f'https://api.pixellab.ai/mcp/images/{j}/download?index={i}'])
B=Image.new('RGB',(5*200,2*210),(40,44,52));dd=ImageDraw.Draw(B)
for i,k in enumerate(ks):
    p=f'art/pixellab-showpieces/raw/{k}_still.png' if suf=='still' else f'art/pixellab-showpieces/raw/{k}_anim/f4.png'
    im=Image.open(p).convert('RGBA');s=192//im.width;im=im.resize((im.width*s,im.height*s),Image.NEAREST);B.paste(im,((i%5)*200+4,(i//5)*210+16),im);dd.text(((i%5)*200+4,(i//5)*210+2),k,fill='white')
B.save(f'/tmp/shw_{suf}.png');print(ks)
