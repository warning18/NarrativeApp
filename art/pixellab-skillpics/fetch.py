import json,time,urllib.request,os,sys
from PIL import Image,ImageDraw,ImageFont
J=json.load(open('art/pixellab-skillpics/jobs.json')); time.sleep(int(sys.argv[1]) if len(sys.argv)>1 else 35)
NB={'basic_focus':'focus_mind','basic_mend':'mending_touch','edict_of_silence':'disorienting_pulse','glass_reflection':'mage_mana_shield','hex_of_ill_luck':'voidkin_entropy_touch','rotting_mark':'plague_bite','shroud_reflection':'celestial_ward'}
rows=[]
for k,l in J.items():
    ps=[]
    for n,j in enumerate(l):
        p=f"art/pixellab-skillpics/raw/{k}_{n}_s{j['seed']}.png"
        if not os.path.exists(p):
            for _ in range(10):
                try: open(p,'wb').write(urllib.request.urlopen(f"https://api.pixellab.ai/mcp/images/{j['job']}/download?index=0",timeout=30).read());break
                except Exception: time.sleep(8)
        ps.append(p)
    rows.append((k,ps))
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',11)
W=Image.new('RGBA',(7*150+20,len(rows)*150),(40,50,64,255)); d=ImageDraw.Draw(W)
for r,(k,ps) in enumerate(rows):
    d.text((4,r*150+2),k,font=F,fill=(231,213,179,255))
    old=Image.open(f'/tmp/sk/assets/icons/skills/{NB[k]}.png').convert('RGBA'); W.alpha_composite(old.resize((96,96),Image.NEAREST),(4,r*150+18)); d.text((4,r*150+118),'today: '+NB[k][:14],font=F,fill=(180,190,200,255))
    for c,p in enumerate(ps[:5]):
        im=Image.open(p).convert('RGBA'); W.alpha_composite(im.resize((112,112),Image.NEAREST),(110+c*118,r*150+14))
W.convert('RGB').save('/tmp/skillpics.png')
