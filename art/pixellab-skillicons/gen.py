"""Skill-icon sample: a bold glyph at 32x32 per skill (pixflux, Apollo, 1 gen). python3 art/pixellab-skillicons/gen.py <key> [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
T="a single bold chunky pixel art game icon glyph, one simple thick shape, centred, filling the picture, very simple silhouette that reads at tiny size, bright cream white with one orange accent colour, flat, transparent background, no text, "
P={'power_strike':T+"a broad sword with a bright impact burst, blade pointing downward",
'rogue_backstab':T+"a solid filled cream white dagger with a wide blade and a cross guard, pointing downward, thick shape",
'fireball':T+"a round fireball with a flame trail",
'cleric_smite':T+"a heavy flanged mace raised up with rays of holy light",
'ranger_aimed_shot':T+"a thick solid cream white arrow pointing up and to the right with a big arrowhead and feathers, no ring",
'dwarf_hammer_blow':T+"a solid filled thick war hammer silhouette in cream white with a big square head and a thick handle, no outline"}
k=sys.argv[1]
r=A.call('create_image_pixflux',{"description":P[k],"width":32,"height":32,"no_background":True,"color_image_base64":b64(pal),"outline":"lineless","shading":"flat shading","detail":"low detail","seed":int(sys.argv[2]) if len(sys.argv)>2 else 17})
jf='art/pixellab-skillicons/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
