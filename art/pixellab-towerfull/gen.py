"""Full Tower set: plates 180x320 (pixflux, Apollo forced, 1 gen a try) and props. Cap 75. python3 art/pixellab-towerfull/gen.py <key> [<key>...]  (a 'key:seed' form retries with another seed)"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
M="dark medieval fantasy megastructure, enormous old masonry, iron bracing, hanging lanterns and cold far-off light, crushing scale, pixel art, dark grey-blue stone, a wide flat empty stone ledge across the whole bottom fifth of the picture, calm uncluttered middle band, no characters, no text, "
PLATES={
# corridors (stairless)
'c1':"a very long arched stone corridor with iron-banded arches and lanterns, front view",
'c2':"a low wide corridor lined with heavy iron cell doors on both sides, front view",
'c3':"a corridor of tall narrow niches filled with candles and carved stone saints, seen from a low angle",
'c4':"a flooded corridor with a channel of dark water down the middle and stepping stones, lanterns, front view",
'c5':"a corridor with a long row of hanging iron cages on chains, front view",
'c6':"a corridor ending far away in a vast bright hall opening, front view",
# closed rooms
'r1':"a close view of a monk's cell with a cot, a small table and one lantern, walls all round, the stone floor runs to the bottom of the picture",
'r2':"a closed armoury, racks of weapons and armour on every wall, walls all round, front view",
'r3':"a closed library, shelves to the ceiling with ladders and a reading table, walls all round, front view",
'r4':"a closed crypt with stone coffins in wall niches, walls all round, seen from a low angle",
'r5':"a closed kitchen with a huge hearth, hanging pots and a long table, walls all round",
'r6':"a tiny closed stone chapel with an altar and one window of cold light, walls all round",
'r7':"a closed round council chamber with a stone round table and high-backed chairs, walls all round",
'r8':"a closed prison block seen from the front, two tiers of barred iron cells with a catwalk, lanterns, walls all round, a flat stone floor in front",
'r9':"a closed forge with an anvil, a cold furnace and iron chains, walls all round",
'r10':"a closed archive room with pigeonholes of scrolls to the ceiling, walls all round",
'r11':"a closed clock room with giant stopped iron gears in the walls, walls all round",
'r12':"a closed treasury vault with a huge round iron-banded door, walls all round, front view",
'r13':"a closed tower room with a spiral stair in the corner going up through a hole in the ceiling, walls all round",
'r14':"a closed cellar with a short stone stair going down in the middle, walls all round",
# halls
'h1':"a colonnade hall, a double row of colossal columns, seen from a very low angle, no stairs",
'h2':"a long vaulted nave with chains of lanterns hanging from the ceiling, front view, no stairs",
'h3':"a vast refectory hall with endless long tables, seen from high looking down, no stairs",
'h4':"a huge round hall with a giant iron orrery of rings hanging in the middle, low angle, no stairs",
'h5':"a vast hall whose floor is flooded with shallow dark water, rows of columns standing in it, lantern light reflected on the water, stone walkways, a flat stone ledge in front",
'h6':"a far side view of a hall of giant empty armour statues in rows, no stairs",
'h7':"a vast hall crossed by several stone bridges at different heights, far side view, no stairs",
'h8':"a hall of iron chains hanging from the ceiling like a forest, seen from a low angle, no stairs",
'h9':"a vast hall with a colossal stair filling the far wall, front view",
'h10':"a hall of stacked balconies and galleries eight levels high with railings, seen from high looking down, no stairs",
'h11':"a vast hall with a double-helix stair, far side view",
'h12':"a vast hall with a huge stair descending into dark water, front view",
'h13':"a vast hall with floating stair fragments over a drop, side view",
'h14':"a great gate hall with gigantic closed iron gates in the far wall, seen from a very low angle, no stairs",
# stairwells
's1':"inside a square stone stairwell seen from the bottom looking up, zigzag stone flights with landings and iron railings and lanterns, walls all round, a flat stone floor in front",
's2':"inside a round stone tower seen from the bottom looking up, a spiral stone stair winding up the inner wall past lanterns, walls all round, a flat stone floor in front",
's3':"a straight stone stair flight in a dark vault, front view",
's4':"a stone stair with landings and a lantern on each landing climbing a wall, seen from the front, a wide flat stone floor in front",
's5':"an iron ladder shaft with rungs going up, front view",
's6':"a broken stair over a gap with missing steps, side view",
's7':"a stone stair bridge between two towers seen from far away, a flat stone terrace in the foreground",
's8':"a wide processional stair with statues on both sides, seen from a low angle",
# shafts and voids
'v1':"a cold open shaft with hanging chains and platforms, seen from high looking down, no stairs",
'v2':"a vertical shaft crossed by one thin stone bridge, side view, no stairs",
'v3':"a shaft with small lanterns drifting upward, seen from low looking up, no stairs",
'v4':"a shaft with a stair along the walls and a bridge, side view",
'v5':"a void with a giant hanging cage elevator on chains, front view, no stairs",
'v6':"a vast void with a tiny far castle standing on a single colossal column, far side view, no stairs",
# special floors
'x1':"a warden's gatehouse with a heavy portcullis and arrow slits, closed room, front view, no stairs",
'x2':"a circular stone arena hall with braziers round the edge, seen from high looking down, no stairs",
'x3':"an enormous empty throne hall with a far throne, seen from a low angle, no stairs",
'x4':"the summit, an open stone terrace under a cold sky at the very top of the tower, front view, no stairs"}
PROPS={
'd1':(32,64,"a tall pole with a torn red banner"),'d2':(48,48,"a small shrine niche with a candle and a carved saint"),
'd3':(32,48,"a standing iron brazier with glowing coals"),'d4':(32,32,"a small kettle on an iron tripod"),
'd5':(48,32,"a stack of wooden crates with a lantern on top"),'d6':(32,32,"a coil of rope and a pair of boots"),
'd7':(48,32,"a pile of grain sacks"),'d8':(32,32,"a rolled bedroll with a blanket and a pillow"),
'k1':(180,160,"a dark silhouette of colossal columns, three dark tones only, no lighting"),
'k2':(180,160,"a dark silhouette of many hanging iron chains, three dark tones only, no lighting"),
'k3':(180,160,"a dark silhouette of hanging iron cages on chains, three dark tones only, no lighting"),
'k4':(180,160,"a dark silhouette of distant stone bridges and arches, three dark tones only, no lighting"),
'k5':(180,160,"a dark silhouette of distant towers and spires, three dark tones only, no lighting"),
'k6':(180,160,"a dark silhouette of thick pipes and valves, three dark tones only, no lighting")}
jf='art/pixellab-towerfull/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[1:]:
    k,_,sd=arg.partition(':');n=len(J.get(k,[]));seed=int(sd) if sd else 100+list(PLATES).index(k) if k in PLATES else (int(sd) if sd else 200+n)
    if k in PLATES:
        r=A.call('create_image_pixflux',{"description":M+PLATES[k],"width":180,"height":320,"no_background":False,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":seed})
    else:
        w,h,d=PROPS[k]
        r=A.call('create_image_pixflux',{"description":"pixel art, transparent background, "+d+", one prop, no background","width":w,"height":h,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
    J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'))
    print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
