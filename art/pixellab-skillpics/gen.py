"""The 7 missing skill pictures, 32x32 create_image_pixflux, Apollo palette forced, 1 gen per call. python3 gen.py <id> <seed>"""
import sys,json,os,base64
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
k,seed=sys.argv[1],int(sys.argv[2])
BASE="16-bit pixel art game skill icon, chunky, one dark 1 px outline, centred, one simple readable symbol filling most of the picture, few colours, flat colour clusters, light from the top left, transparent background, no text, "
D={'basic_focus':"a bright blue-white glowing orb at the centre with four small light rays pointing inward from the corners, gathering energy, calm focus",
'basic_mend':"a rolled white cloth bandage with a small red cross on it, plain, tending a wound",
'edict_of_silence':"a cream parchment scroll sealed with a red wax seal, a dark closed mouth slit above the seal, a decree that silences",
'glass_reflection':"a round mirror shard of pale blue glass throwing back a bright white flash, with a thin violet-grey rim",
'hex_of_ill_luck':"a crooked purple hex sign drawn over a small die: crossed jagged lines in magenta-violet, bad luck",
'rotting_mark':"a dark purple mark of rot on a die face, with sickly green mould spots and small drips, decay",
'shroud_reflection':"a pale white-violet crescent of light turned back from a dark folded shroud cloth, a returned beam"}
pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
r=A.call('create_image_pixflux',{"description":BASE+D[k],"width":32,"height":32,"no_background":True,"color_image_base64":pal,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","seed":seed})
jf='art/pixellab-skillpics/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(dict(job=A.field(r,'job_id'),seed=seed));json.dump(J,open(jf,'w'));print(k,seed,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
