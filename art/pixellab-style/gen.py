"""Style test for the skill pictures: brutalist stone + ink. create_image_pixen 64x64 transparent, 1 gen per call, cap 20. python3 gen.py <subject> <A|B> [seed]"""
import sys,json,re,subprocess
BASE=("Pixel art skill picture, 64x64, the EFFECT only: no person, no hand, no gem, no diamond, no frame, no letter, no halo, no background, centred on transparency. "
"Palette: near-black, three cold greys, bone white, and exactly ONE accent colour (%s). Flat tones, a few big bold shapes that stay readable at 16 pixels. ")
ST={'A':"INK FIRST: one or two violent black-and-bone brush strokes with dry-brush ends and ink splatter, the effect cut into the stroke itself, thick black ink, bone white paper-dry edges. ",
'B':"STONE FIRST: the effect built out of monolithic concrete slabs, hard flat planes, huge chipped edges, deep black shadow, ink drips and dry-brush at the edges. "}
SUB={'warrior_troll_rite':("moon blue","a wide curved slash arc with a crescent moon shape"),
'warrior_goblin_hammer':("ember orange","a heavy hammer blow striking with a burst of sparks"),
'warrior_naga_wave':("sea teal","a rising wave curling over"),
'warrior_human_vow':("pale gold","one clean sword slash curve"),
'warrior_voidkin_blow':("violet","a slash broken in the middle with tally strokes around the gap"),
'heavy_strike':("earth ochre","a heavy downward strike impact, a crushing blow"),
'fireball':("fire red-orange","a fireball flying, round burning mass with a tail of flame")}
R2={('warrior_voidkin_blow','A'):"two thick black brush strokes forming one slash broken in the middle by a gap, violet drips and four small tally marks, no scroll, no object",
('warrior_voidkin_blow','B'):"a concrete slab split in two halves by a violet crack with a gap between the halves, four small tally strokes, flat and bold, no cube",
('warrior_human_vow','A'):"one sweeping curved black-and-bone brush stroke like a sword cut, tapering at both ends, dry-brush end, ink splatter, one streak of pale gold, no sword, no handle",
('warrior_human_vow','B'):"a curved blade-shaped cut in a concrete wall with a pale gold line of light inside the cut, no sword, no tile, no border",
('heavy_strike','A'):"a huge black ink impact burst, a heavy brush smash with splatter radiating outward and ochre cracks, no sword, no blade"}
s,m=sys.argv[1],sys.argv[2];seed=int(sys.argv[3]) if len(sys.argv)>3 else 1
acc,what=SUB[s]
if int(sys.argv[3] if len(sys.argv)>3 else 1)>=2: what=R2.get((s,m),what)
a={"description":BASE%acc+ST[m]+"Subject: "+what+".","width":64,"height":64,"no_background":True,"outline":"single color black outline","detail":"medium detail","seed":seed}
o=subprocess.run(['python3','tool/pixellab_client.py','call','create_image_pixen',json.dumps(a)],capture_output=True,text=True).stdout
j=re.search(r'job_id"?: "?([0-9a-f-]{36})',o);print(s,m,seed,j.group(1) if j else o[:200],flush=True)
open('art/pixellab-style/jobs.txt','a').write(f"{s} {m} {seed} {j.group(1) if j else ''}\n")
