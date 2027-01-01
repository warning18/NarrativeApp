"""Peoples' die faces: create_image_pixen 64x64 transparent, 1 gen per call, cap 50. python3 gen.py <id> [seed]"""
import re,sys,json,subprocess
doc=open('docs/art/die-faces-plan.md').read()
COMMON=re.search(r'## Common prompt start\n"(.*?)"\n',doc,re.S).group(1)
P={m.group(1):m.group(3) for m in re.finditer(r'\| `([a-z_]+)` \| (.*?) \| (.*?)\. \|',doc)}
COMMON=COMMON.replace("flat colours in a few tones with one shadow tone","flat colours in three tones only, very bold simple shapes with few details that stay readable when reduced to 16 pixels")
DAY={'warrior_troll_rite_day':"a massive standing stone monolith lit by a low golden sun, short rays of golden light on its side, warm gold and stone grey, flat bold shapes, nothing else",
'ranger_troll_volley_day':"one sun-gold arrow nocked on a taut bowstring, a large golden sun disc behind it, flat bold shapes, nothing else",
'rogue_troll_faces_day':"a dagger blade stopped by a golden sun disc, the blade pressed against the disc, flat bold shapes, nothing else"}
GV={'warrior_goblin_hammer_3':"a huge riveted brass hammer with a smoking pipe on its head and glowing orange cracks, a big orange blast of sparks",
'ranger_goblin_arrows_2':"three brass crossbow bolts fanned out from one small riveted brass crossbow, a trail of orange sparks on each",
'ranger_goblin_arrows_3':"five brass crossbow bolts fanned out from one riveted brass crossbow with a cracked glowing stock, a trail of orange sparks on each",
'rogue_goblin_stink_3':"a big cracked brass bomb with glowing cracks bursting in a large green poison cloud, a sizzling fuse",
'cleric_goblin_machine_3':"a tall patched riveted brass machine with two chimneys puffing pale green-white healing steam, glowing orange cracks, a few sparks",
'mage_goblin_spark_3':"a big double-barrel riveted brass pump with glowing cracks and a large fiery ink flame with orange sparks"}
P.update(DAY);P.update(GV)
EFF="Draw the visual EFFECT itself, made of light, motion, water, smoke, sparks or ink (a streak, an arc, a burst, a splash, a cloud, a swirl); NOT a held object, NOT a weapon lying still, NOT a box, NOT a gem or crystal, NOT a diamond shape. "
P2={'warrior_troll_rite':"a curved cold blue-white slash arc of moonlight, a wide crescent swipe with a thin trailing streak and a few small sparks, nothing else",
'warrior_human_vow':"one clean curved slash streak of pale gold light, thin at both ends and bright in the middle, with one small gold spark, nothing else",
'ranger_troll_volley':"three arrows flying up-right together, each leaving a long cold moon-blue trail of light, pale arrowheads, nothing else, no person, no armour",
'ranger_naga_roots':"thick pale roots bursting up out of cracked ground in a fan, teal water splashing between them, nothing else",
'rogue_naga_quicksand':"a round swirling whirlpool of teal sand and water, no square, no border, no stones, nothing else",
'cleric_naga_balm':"soft teal water drops rising upward like gentle rain with small pale gold healing sparkles, a small teal swell ripple at the bottom, nothing else",
'cleric_human_protect':"a wide curved arc of pale gold light like a raised guard with soft rays fanning from it, nothing else, no person, no shield figure",
'cleric_voidkin_wound':"two violet wound slashes joined by a thin glowing thread between them, nothing else, no ribbon, no bow",
'mage_voidkin_ink':"violet ink drops falling from a brush stroke, three small tally marks inside the drops, nothing else",
'warrior_voidkin_blow':"a violet slash streak of light broken in the middle, with a few small violet tally strokes floating around the gap, nothing else"}
P3={'ranger_goblin_arrows_2':"exactly three brass bolts fanned out in a row like a hand of cards, with a small riveted brass crossbow behind them, a trail of orange sparks on each bolt",
'cleric_human_protect':"a big curved crescent rim of pale gold light with soft rays inside it, empty in the middle, nothing inside, no person, no armour, no shield, flat and bold",
'cleric_naga_balm':"soft teal water rings spreading out in a gentle ripple with a few pale gold sparkles rising from it, flat and bold, no gem, no crystal",
'warrior_human_vow':"a single sweeping curved brush-stroke of pale gold paint in the air, like the cut of a sword, tapering to a point at both ends, nothing else, flat and thin",
'warrior_voidkin_blow':"a sweeping curved brush-stroke of violet paint broken into two halves with a gap between them, and three short upright tally marks beside the gap, flat and thin, nothing else"}
i=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 1
if seed>=2: COMMON=COMMON+EFF;P[i]=P2.get(i,P[i])
if seed>=3: P[i]=P3.get(i,P[i])
a={"description":COMMON+P[i]+".","width":64,"height":64,"no_background":True,"outline":"single color black outline","detail":"medium detail","seed":seed}
o=subprocess.run(['python3','tool/pixellab_client.py','call','create_image_pixen',json.dumps(a)],capture_output=True,text=True).stdout
j=re.search(r'job_id"?: "?([0-9a-f-]{36})',o);print(i,seed,j.group(1) if j else o[:300],flush=True)
open('art/pixellab-faces/jobs.txt','a').write(f"{i} {seed} {j.group(1) if j else ''}\n")
