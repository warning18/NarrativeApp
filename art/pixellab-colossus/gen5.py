"""Fight-view plates, GENERATED for the new camera (behind the hero, looking down a floor that runs away), 180x320 create_image_pixen, 1 gen each.
python3 gen5.py <key> <seed>"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
CAM="16-bit pixel art background plate, portrait, dark ink outline, flat colour clusters, few tones per material, no smooth gradient, no fine noise. The view is from a point just above the near edge of one long continuous flat floor that runs straight away from the bottom edge to a far place about 58 percent down from the top, strong one-point perspective with converging lines in the floor (tiles, planks, stones, carpet) so the depth reads at once, a very wide floor: at the far standing place the clear empty flat floor is still about two thirds of the picture width (a wide plaza or wide hall, the walls far apart at the sides, not a narrow corridor), the whole foreground is plain empty floor, nothing in the foreground, no camera, no photographer, no person, no creature, no object in front, no text, the top third is calm, dark and quiet, the Tower's feeling: dark blue-grey stone, lanterns on the far walls, banners, cold light, "
P={
'T1':CAM+"a wide stone square or street leading to the Tower's great dark door at the far end, wet cobbles, lanterns on both walls, a few banners, the door under a heavy arch",
'T2':CAM+"an inner hall with a long tiled floor, stone columns along both sides, hanging banners, a far wall with a dark doorway, candlelight on the sides",
'T3':CAM+"inside a wide stone gallery or broad covered bridge, a wide plank and stone floor running away, tall arched windows with pale blue light on both sides, lanterns",
'T4':CAM+"snowy ramparts, a broad stone terrace walk covered in thin snow running away with low crenellated parapets far at the sides, banners on the walls, a dark tower at the far end, falling snow, grey sky",
'T15':CAM+"a candle nave, a long stone aisle floor running away between rows of pews and tall candles, blue vaulted ceiling, hundreds of small candle flames, a far altar in shadow",
'T25':CAM+"a great snowy hall, a long stone floor with snow drifting in from a broken roof, columns and torn banners on both sides, a far stair, cold blue light",
'D1':CAM+"a green forest path running away between huge dark trees, moss and ferns, a few fireflies, deep green shadows (not the Tower: the Green Descent)",
'D2':CAM+"a tunnel of giant roots with a stone path running away to a lit door at the far end, moss and ferns, dark green (the Green Descent)",
'D3':CAM+"green mossy stone vaults, a long flagstone floor running away under arches, moss and small lantern light, dark green (the Green Descent)",
'D4':CAM+"a flooded stone nave, a wide stone causeway running away between black water and tall pale arches, moss, dark teal and green (the Green Descent)"}
k,seed=sys.argv[1],int(sys.argv[2])
r=A.call('create_image_pixen',{"description":P[k],"width":180,"height":320,"no_background":False,"view":"high top-down","outline":"single color black outline","detail":"medium detail","seed":seed})
jf='art/pixellab-colossus/jobs5.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l or 'job' in l])
