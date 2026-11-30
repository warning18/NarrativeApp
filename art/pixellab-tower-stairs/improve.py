"""Improve pass: img2img from the concepts (strength 300 keeps layout), 1 gen each. python3 art/pixellab-tower-stairs/improve.py [ids] [strength] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
sys.path.insert(0,'art/pixellab-tower-stairs');from gen import pal_img,b64
from PIL import Image
R='art/pixellab-tower-stairs/raw/'
INIT0={'band1':R+'band1b_0/get_image_0.png','band2':R+'band2_0/get_image_0.png','band3':R+'band3b_init.png'}
BASE="dark pixel art game background, ink look, richer depth with a darker foreground and a lighter distance, worn chipped stone with visible texture and wear on the steps, a clear warm-free cool light falling across the stairs, no snow, no rain, no fog, no mist, no clouds, no particles, no wind streaks, no text, no letters, no people, "
INIT={'band2':R+'det2_band2/get_image_0.png','band3':R+'imp2_band3/get_image_0.png'}
T={'band1':"the same spiral stair, torch glow lighting the steps and wall nearby, a red banner with soft cloth folds, an iron chain and a bracket on the wall",
'band2':"the same broad stair, the same window light across the steps, but the hall filled in, absolutely no black or empty void anywhere, every wall covered with grey stone bricks from edge to edge: two tall stone side walls full of bricks, side walls of stone with pillars and a second arch, a lit wall sconce and torch, hanging iron chains and a small chandelier, a worn carpet runner up the middle of the stairs, a statue in an alcove on a landing, broken stones and rubble on the floor, a red banner with folds",
'band2_old':"the same broad stair under the arch, window light falling across the steps in a pale shaft, a red banner with soft cloth folds, a small alcove in the wall and an iron bracket",
'band3':"the same wide stair at the top of the tower, but fuller: iron braziers with flames and torches on the parapets, several tattered red banners, crenels with arrow slits, scattered stones, a weapon rack and a broken catapult beside the stair, the distant keep with more detail, sky light picking out the stone edges, plain sky with no clouds",
'band3_old':"the same open stair between battlements, pale sky light on the parapets, a plain empty sky with no clouds, a red banner with folds and nothing written on it, an iron bracket"}
jf='art/pixellab-tower-stairs/jobs_detail.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else []
st=int(sys.argv[2]) if len(sys.argv)>2 else 300;seed=int(sys.argv[3]) if len(sys.argv)>3 else 63
for k,p in INIT.items():
    if only and k not in only:continue
    r=A.call('create_image_pixflux',{"description":BASE+T[k],"width":180,"height":320,"no_background":False,"init_image_base64":b64(Image.open(p).convert('RGB')),"init_image_strength":st,"color_image_base64":b64(pal_img()),"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
    jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
