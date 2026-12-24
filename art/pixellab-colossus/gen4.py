"""Three new Tower giants, two options each, 180x320 create_image_pixen, 1 gen each. python3 gen4.py <10A|10B|15A|15B|25A|25B> <seed>"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
S="16-bit pixel art, dark ink outline, flat colour clusters, few tones per material, no smooth gradient, no fine noise, realistic dark terrifying giant seen from the ground far below with strong foreshortening, rounded eroded shapes, no spikes, no spires, no crown of points, no armour plates, no jewels, no gold, the colours of the Tower: dark blue-grey stone, muted teal shadows, pale cold light, a little warm candle light, portrait scene, the lowest quarter of the picture is calm, dark and empty floor, no text, no characters, no UI"
D={
'10A':"a colossal bell-ringer giant made of the Tower's black stone with an enormous dark bronze bell for its chest and head, long iron chains hanging from its arms down to the floor like bell ropes, leaning over the viewer inside a great domed stone rotunda with pale light from the dome, "+S,
'10B':"a colossal hooded judge giant of dark stone, face a blank pale stone mask with two thin slits, wrapped in iron chains and hanging censers, one huge stone hand reaching down toward the viewer with chains falling from its fingers, inside a great domed stone rotunda with pale light from the dome, "+S,
'15A':"a colossal giant made of melted candle wax and tall candles, a smooth pale half-melted wax face, arms of dripping wax reaching down toward the viewer, thousands of candle flames, standing in a vaulted blue stone nave, "+S,
'15B':"a colossal robed giant whose long robes are hung with hundreds of glowing lanterns and chains, his head a huge iron lantern cage with a pale flame inside, a blue stone nave with candles, "+S,
'25A':"a colossal giant draped in a torn shroud of old banners and snow, hunched over the viewer, face hidden in the folds, two long stone hands, standing in a great stone hall with a stair at the far end and snow falling through a broken roof, "+S,
'25B':"a colossal kneeling giant whose body is built from the Tower's own stone stairs, banisters and hanging banners, a bowed stone head, snow on its shoulders, chains hanging from it, in a great snowy stone hall with a stair at the far end, "+S}
k,seed=sys.argv[1],int(sys.argv[2])
r=A.call('create_image_pixen',{"description":D[k],"width":180,"height":320,"no_background":False,"view":"side","outline":"single color black outline","detail":"medium detail","seed":seed})
jf='art/pixellab-colossus/jobs4.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l or 'job' in l])
