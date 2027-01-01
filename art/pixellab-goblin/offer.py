"""Clan offer pictures: create_image_pixen 64x64, 1 generation each. python3 offer.py <id> [seed]"""
import sys,json,re,subprocess
BASE=("Pixel art, 64x64, transparent background: ONE big shape on empty ground, side view, no frame, no letters, no numbers, no symbols, no person, no hand, no halo, no glow. "
"Brutalist stone and flat black ink: heavy slab-like blocks with hard straight edges, only two or three large flat greys, near-black ink, dry-brush at the edges, a thin bone-white rim light on one side, thick black outline. Goblin workshop: a touch of rust and at most one small ember accent. ")
S={'bigger_workshop':"A long stone workshop bench slab with a row of square slots cut in its top: four slots hold rough stone and iron parts, and one more part, a small stone block, is dropping into the fifth empty slot.",
'ink_tank':"A squat stone tank brim-full of flat black ink, the ink has a bone white edge, one big wave of black ink curls over the rim and spills down the side in a brush-stroke gesture, standing on bare ground."}
w=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 7
a={"description":BASE+S[w],"width":64,"height":64,"no_background":True,"outline":"single color black outline","detail":"medium detail","seed":seed}
o=subprocess.run(['python3','tool/pixellab_client.py','call','create_image_pixen',json.dumps(a)],capture_output=True,text=True).stdout
print(w,seed,re.findall(r'(?:job_id|cost|error)[^\n]*',o)[:3]);open(f'art/pixellab-goblin/raw/offer_{w}_{seed}.txt','w').write(o)
