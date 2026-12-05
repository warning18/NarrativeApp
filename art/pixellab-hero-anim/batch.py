"""Hero idle and walk batch: template breathing-idle east for the 4 human states and the 19 new figures, skeleton-v3 walking east for the 19 new figures (the elf warrior's idle and walk are the sample).
python3 art/pixellab-hero-anim/batch.py idle|walk"""
import sys,json,re,subprocess
HUMAN={'human_mage':'6ba1dc51-69ab-4e8f-a406-866935517e50','human_rogue':'9a4b92f1-37b8-49f5-a34d-11b2fe0373e8','human_cleric':'798d283e-d68e-411e-b64e-916ea922bb99','human_ranger':'c12e5b2d-4d22-41b6-9f92-9aa8f3a2ace9'}
ids={}
j=json.load(open('art/pixellab-hero-doll/jobs_turn.json'))
for people in ['elf','dwarf','orc','voidkin']:
    for c in ['warrior','mage','rogue','cleric','ranger']:
        k=f'{people}_{c}_char'
        if k in j:ids[f'{people}_{c}']=re.search(r'id: (\S+)',j[k][0 if k=='elf_cleric_char' else -1]).group(1)
# the elves with weapons replaced the first elf cleric, mage, rogue and warrior ids (the last _char entry per key is the weapon version where made)
NEW={k:v for k,v in ids.items() if k!='elf_warrior'}
mode=sys.argv[1];log='art/pixellab-hero-anim/jobs_batch.json'
try:jobs=json.load(open(log))
except Exception:jobs={}
targets=dict(HUMAN) if mode=='idle' else {}
if mode=='idle':targets.update(NEW)
else:targets=dict(NEW)
import time
for k,cid in targets.items():
    if k in jobs and mode in jobs[k] and str(jobs[k][mode][1]).startswith(('1 gen','3 gen')):continue
    if mode=='idle':a={"character_id":cid,"template_animation_id":"breathing-idle","animation_name":"idle_east","directions":["east"]}
    else:a={"character_id":cid,"template_animation_id":"walking","mode":"skeleton-v3","animation_name":"walk_skel","directions":["east"]}
    for _try in range(60):
        r=subprocess.run(['python3','tool/pixellab_client.py','call','animate_character',json.dumps(a)],capture_output=True,text=True).stdout
        if 'job slots' not in r:break
        subprocess.run(['python3','tool/pixellab_client.py','wait','1'],capture_output=True,text=True,timeout=900);time.sleep(5)
    c=re.search(r'cost: (.*)',r);jobs.setdefault(k,{})[mode]=[cid,c.group(1) if c else r[:150]]
    print(k,mode,c.group(1) if c else r[:150],flush=True);json.dump(jobs,open(log,'w'))
