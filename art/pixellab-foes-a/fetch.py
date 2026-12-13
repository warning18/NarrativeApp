import json,subprocess,time,os,sys,shutil,zipfile
J=json.load(open('art/pixellab-foes-a/jobs.json'))
for k in sys.argv[1:]:
    j=J[k][-1]
    if k=='void_hound':
        O='/tmp/fa_'+k
        for _ in range(12):
            r=subprocess.run(['python3','tool/pixellab_client.py','call','get_image',json.dumps({"job_id":j}),'--save',O],capture_output=True,text=True)
            if 'completed' in r.stdout or 'failed' in r.stdout:break
            time.sleep(5)
        if os.path.exists(O+'/get_image_0.png'):shutil.copy(O+'/get_image_0.png',f'art/pixellab-foes-a/raw/{k}_{len(J[k])-1}.png')
        else:print(r.stdout[:200])
    else:
        z=f'/tmp/fa_{k}_{len(J[k])-1}.zip';d=f'art/pixellab-foes-a/raw/{k}_{len(J[k])-1}'
        subprocess.run(['curl','-sS','-o',z,f'https://api.pixellab.ai/mcp/characters/{j}/download'])
        try:zipfile.ZipFile(z).extractall(d);print(k,os.listdir(d))
        except Exception as e:print(k,'not ready',e)
