"""python3 clip.py <weapon> <job_of_first_frame> <seed> '<action>' : animate_image 8 frames from raw/<weapon>_first_1.png, then download frames"""
import sys,base64,json,subprocess,re,time,os
w,seed,action=sys.argv[1],int(sys.argv[2]),sys.argv[3]
b=base64.b64encode(open(f'art/pixellab-goblin/raw/{w}_first_1.png','rb').read()).decode()
a={"first_frame_base64":b,"action":action,"frame_count":8,"no_background":True,"seed":seed}
o=subprocess.run(['python3','tool/pixellab_client.py','call','animate_image',json.dumps(a)],capture_output=True,text=True).stdout
print(re.findall(r'(?:job_id|cost)[^\n]*',o)[:3],flush=True)
open(f'art/pixellab-goblin/raw/{w}_clip_{seed}.txt','w').write(o)
