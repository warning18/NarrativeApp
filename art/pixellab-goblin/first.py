"""Goblin weapon first frames: create_image_pixen 64x64 transparent, 1 generation. python3 first.py <weapon> [seed]"""
import sys,json,re,subprocess
BASE=("Pixel art, 64x64, transparent background: the WEAPON ONLY, complete, seen from the side: no hand, no person, no face, no symbol, no letters, no halo, no frame. "
"Brutalist weight and ink: heavy slab-like riveted shapes, thick black outline, chipped edges, soot. Goblin workshop look: brass, rust orange-brown iron, a little green patina, bone-white highlights, near-black shadow. Comic, unstable, overbuilt, patched with bolts and plates. ")
BR=("Pixel art, 64x64, transparent background: the WEAPON ONLY, side view, no hand, no person, no face, no symbol, no letters, no halo, no frame, no shiny brass, no rivet rows, no rings, no barrel. "
"Brutalist and abstract, the silhouette says it: a huge raw monolithic block with hard straight edges, only two or three large flat planes, light from one side, cracks and rust streaks, suggested by a few ink strokes, dry-brush ink at the edges, weight before decoration. Palette: cold grey stone, near-black ink, rust, ONE small glowing ember slit as the only sign of a goblin machine, at most a touch of goblin green. ")
B={'hammer':"A war hammer whose head is ONE enormous raw slab of stone and dark iron, a brutal rectangular block far too big for its thin plain handle, the handle short and black, the slab raised diagonally to fall, one small glowing orange ember slit on its face."}
W={'hammer':"A rocket-driven war hammer: a huge riveted brass and rust iron hammer head like a boiler drum, a rocket strapped to each side of it, a long bolted handle, a little smoke, raised diagonally ready to fall.",
'crossbow':"An auto-crossbow: a clanking brass and rust crossbow with a gear and a magazine box of bolts on top, a crank, four heavy bolts loaded, patched with plates, aimed to the right.",
'bomb':"A stink bomb: a fat round brass bomb with rivets, a lit fuse, a cracked seam leaking a little green vapour, patched with a plate and straps.",
'machine':"A healing machine: a squat brass boiler on legs with two chimneys, pipes and a pressure gauge, a valve wheel, patched plates, warm steam just starting from the top.",
'pump':"An ink pump: a brass and iron hand pump with a big cylinder, a long lever handle and a nozzle, a black ink tank on the side, patched with bolts, aimed to the right."}
w=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 1
a={"description":(BR+B[w]) if w in B else (BASE+W[w]),"width":64,"height":64,"no_background":True,"outline":"single color black outline","detail":"medium detail","seed":seed}
o=subprocess.run(['python3','tool/pixellab_client.py','call','create_image_pixen',json.dumps(a)],capture_output=True,text=True).stdout
print(w,seed,re.findall(r'(?:job_id|cost|error)[^\n]*',o)[:3]);open(f'art/pixellab-goblin/raw/{w}_first_{seed}.txt','w').write(o)
