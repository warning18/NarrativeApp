"""Six fight signs, create_image_pixen 24x24 transparent, cap 20 gens. python3 gen.py <sign> <seed>"""
import subprocess,json,re,sys
STY="Pixel art game icon, medieval ink style, worn steel and bone, a thick dark outline, a clear single silhouette that reads in one second at a tiny size, flat colours with one shadow tone, no glow, no halo, no text, no background, centred. "
S={'sword':"A single straight sword, blade up, steel blade, bone grip, simple crossguard.",
'target':"An archery target: concentric rings of worn red and bone colour with one arrow stuck in the centre.",
'shield':"A heater shield, dark wood and worn steel rim, a plain boss in the middle.",
'hand':"An open raised hand, palm facing forward, five fingers spread, bone colour.",
'quill':"A feather quill leaning in a small ink pot, dark blue ink.",
'wave':"A swelling wave rising out of a cup, teal water curling over the rim."}
sign,seed=sys.argv[1],int(sys.argv[2])
a={"description":STY+S[sign],"width":24,"height":24,"no_background":True,"outline":"single color black outline","detail":"medium detail","seed":seed}
o=subprocess.run(['python3','tool/pixellab_client.py','call','create_image_pixen',json.dumps(a)],capture_output=True,text=True).stdout
j=re.search(r'job_id"?: "?([0-9a-f-]{36})',o);print(sign,seed,j.group(1) if j else o[:300])
