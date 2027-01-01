"""Clan offers, generated at 96x96 (create_image_pixen, 1 generation). python3 offer96_gen.py <id> [seed]"""
import sys,json,re,subprocess
BASE=("Pixel art, 96x96, transparent background: strict SIDE view at eye level, ONE huge object standing on empty flat ground, nothing else. "
"Dark slate stone of a brutalist style: two or three huge angular facets, flat shades of only three dark slate greys (near-black, dark slate, mid slate, one thin pale rim light), very thick black outline. "
"NO wall bricks, NO cobblestones, NO small details, NO legs, NO flame, NO letters, NO numbers, NO person, NO hand, NO halo, NO isometric view. ")
S={'steady_hands':"One huge cracked boulder of dark slate stone, a thin glowing orange crack running down its face, the crack held shut by two heavy black iron clamps across it.",
'spare_parts':"A low heap of broken angular slabs of dark slate stone piled together, a few round gold coins spilled on the ground at its foot.",
'sticky_mixture':"A huge boulder of dark slate stone split open by a crack, thick poison-green slime pouring from the crack in heavy round drips down the stone into a pool of green slime on the ground."}
w=sys.argv[1];seed=int(sys.argv[2]) if len(sys.argv)>2 else 3
a={"description":BASE+S[w],"width":96,"height":96,"no_background":True,"view":"side","outline":"single color black outline","detail":"medium detail","seed":seed}
o=subprocess.run(['python3','tool/pixellab_client.py','call','create_image_pixen',json.dumps(a)],capture_output=True,text=True).stdout
print(w,seed,re.findall(r'(?:job_id|cost|error)[^\n]*',o)[:3]);open(f'art/pixellab-goblin/raw/offer96_{w}_{seed}.txt','w').write(o)
