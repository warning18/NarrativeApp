import json,subprocess,time,os,shutil,sys
from PIL import Image
J=json.load(open('art/pixellab-skillfx/jobs_b1.json'));suf=sys.argv[1]  # still or anim
os.makedirs('art/pixellab-skillfx/raw/b1',exist_ok=True)
ks=[k[:-len(suf)-1] for k in J if k.endswith('_'+suf)]
for n in ks:
    j=J[n+'_'+suf][-1];O=f'/tmp/b1/{n}_{suf}';os.makedirs(O,exist_ok=True)
    for _ in range(25):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j}),'--save',O],capture_output=True,text=True)
        if 'completed' in r.stdout:break
        time.sleep(8)
    if suf=='still':shutil.copy(O+'/get_image_0.png',f'art/pixellab-skillfx/raw/b1/{n}_still.png')
    else:
        d=f'art/pixellab-skillfx/raw/b1/{n}_anim';os.makedirs(d,exist_ok=True)
        for i in range(9):
            if not os.path.exists(f'{d}/f{i}.png') or os.path.getsize(f'{d}/f{i}.png')<100:subprocess.run(['curl','-sS','-o',f'{d}/f{i}.png',f'https://api.pixellab.ai/mcp/images/{j}/download?index={i}'])
B=Image.new('RGB',(4*200,3*200),(40,44,52))
for i,k in enumerate(ks):
    p=f'art/pixellab-skillfx/raw/b1/{k}_still.png' if suf=='still' else f'art/pixellab-skillfx/raw/b1/{k}_anim/f4.png'
    im=Image.open(p).convert('RGBA').resize((192,192),Image.NEAREST);B.paste(im,((i%4)*200+4,(i//4)*200+4),im)
B.save(f'/tmp/b1_{suf}.png');print(ks)
