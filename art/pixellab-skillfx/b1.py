"""Batch 1 showpieces: stills (pixflux 96x96, Apollo palette, lineless) then animate_image 8 frames. python3 art/pixellab-skillfx/b1.py still <key..> | anim <key..> | all-stills"""
import sys,json,io,base64,os,subprocess,time
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-skillfx/jobs_b1.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
P={
'dust':("pixel art burst of grey-brown dust cloud and flying rock debris spreading outward along the ground, soft puffs and small chunks, no character","the dust cloud billowing outward and rising while the chunks fly and fall, then thinning away"),
'burst':("pixel art fireball explosion: a big round burst of orange, yellow and white flame with embers and sparks flying outward, no character","the explosion expanding fast to a huge bright burst, then breaking into drifting embers and fading"),
'sigil':("pixel art glowing gold and white circular sigil with a lantern symbol in the centre and a ring of runes, drawn in light, flat, no character","the sigil being drawn stroke by stroke in light, then flaring bright"),
'hand':("pixel art an open human hand with five clear fingers, palm facing the viewer, drawn as a dark red ink stencil handprint with brush edges and a few ink drips, no gold, no character","the hand being drawn in ink strokes, then pressing down and the ink running and fading"),
'roots':("pixel art bright green living vines and roots with a few leaves and small thorns bursting up out of a cracked stone floor in a cluster, reaching upward like grasping fingers, mossy, glowing green, no trunk, no tree, no character","the roots bursting up out of the ground fast, writhing and whipping around, stone chips flying"),
'meteor':("pixel art a burning meteor falling diagonally, a rock wrapped in orange and yellow flame with a long fire trail, no character","the meteor streaking down diagonally and slamming into the ground in a fiery explosion"),
'void':("pixel art a black sphere of void with a thin white-violet rim, cracks of light and a shockwave ring, stars winking out, no character","the black sphere swelling and unfolding into a wide shockwave ring, then collapsing"),
'lightning':("pixel art three jagged white and blue lightning bolts striking down with a bright flash and sparks, no character","the bolts striking down one after another with bright flashes and sparks, then flickering out"),
'arrows':("pixel art a volley of six very large arrows falling steeply from above, thick bold shafts, big steel arrowheads and white feathers, strong silver motion streaks, two arrows already stuck in the ground at the bottom, no character","the arrows raining down at a slant and sticking into the ground"),
'blade':("pixel art a huge curved crimson and white blade arc sweeping, a crescent slash of dark red light with sparks, no character","the red blade arc sweeping down across and fading to sparks"),
'flame':("pixel art a tall column of warm white and gold flame like a great lantern flame with soft light rays, no character","the tall flame rising up and flaring with soft rays of light, then dimming"),
'stonefoot':("pixel art a ruined weathered stone statue of a giant bare foot, a full foot with five clear toes and an ankle stump, grey granite covered in moss and cracks, standing on the ground, three-quarter view, no character",""),
'frost':("pixel art falling snow and sharp ice crystals bursting outward in a ring, pale blue and white, no character","the ice crystals bursting outward and the snow swirling down, then settling and fading"),
}
mode=sys.argv[1];keys=sys.argv[2:] if len(sys.argv)>2 else list(P)
for k in keys:
    if mode=='still':
        r=A.call('create_image_pixflux',{"description":P[k][0],"width":96,"height":96,"no_background":True,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":21})
        J.setdefault(k+'_still',[]).append(A.field(r,'job_id'))
    else:
        f=Image.open(f'art/pixellab-skillfx/raw/b1/{k}_still.png').convert('RGBA')
        r=A.call('animate_image',{"action":P[k][1],"frame_count":8,"first_frame_base64":b64(f),"no_background":True,"seed":5})
        J.setdefault(k+'_anim',[]).append(A.field(r,'job_id'))
    json.dump(J,open(jf,'w'));print(k,mode,r[:90].replace('\n',' | '),'|',[l for l in r.split('\n') if 'cost' in l][:1],flush=True)
