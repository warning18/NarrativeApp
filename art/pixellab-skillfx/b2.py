"""Batch 2 style families: 64x64 stills (pixflux, Apollo palette, lineless) then animate_image 8 frames. python3 art/pixellab-skillfx/b2.py still|anim [keys]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-skillfx/jobs_b2.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
P={
'slash':("pixel art motion streak: two thin curved arcs of bright silver and white light crossing each other in an X shape, tapering at the ends, with a few tiny sparks, nothing else, no sword, no blade, no hand, no character","the slash cutting across fast, flaring and then fading into sparks"),
'heavy_slash':("pixel art motion streak: a single thick wide crescent arc of orange and white fire-light, heavy and bold, tapering at both ends, with sparks, nothing else, no axe, no scythe, no weapon, no hand, no character","the heavy slash crashing down with a big impact flash, then fading"),
'impact':("pixel art a heavy blunt impact: a bright white starburst shockwave ring with cracks radiating from the centre and flying stone chips, no character","the impact bursting out with a shock ring and cracks, then settling"),
'pierce':("pixel art a piercing thrust: a single long thin white and silver spear-point streak of light with a bright tip flare and a small ring, no weapon, no character","the thrust shooting forward in a straight line, flaring at the tip, then fading"),
'bolt':("pixel art a crackling violet arcane bolt: a jagged streak of violet and white energy with a glowing head and sparks, no character","the bolt zapping forward crackling, then bursting at its end and fading"),
'flame':("pixel art a column of flame: a tall roaring orange and yellow fire with a white-hot core and embers rising, no character","the flames roaring up and flickering, embers rising, then dying down"),
'heal':("pixel art a healing glow: soft green and white sparkles and small crosses rising in a swirl around a warm light, no character","the sparkles swirling up and a warm glow pulsing, then fading"),
'radiance':("pixel art a radiant holy light: a bright gold and white burst of rays with a soft halo ring, no character","the golden light blooming out in rays and a halo, then softly fading"),
'holy_fire':("pixel art a holy white and gold fire: a pillar of pale flame with a golden halo and drifting ash, no character","the pale holy flame rising and flaring, ash drifting, then fading"),
'shield':("pixel art a magical shield: a glowing blue and white round shield of light made of hex plates with a bright rim, no character","the shield snapping into place, rippling and flashing where a blow lands, then fading"),
'stone_shield':("pixel art a wall of grey stone slabs rising out of the ground with cracks and moss, dust at the base, no character","the stone slabs grinding up out of the ground and settling with a puff of dust"),
'shout':("pixel art a war shout: concentric curved sound-wave rings expanding outward in orange and white with jagged edges, no character","the rings expanding outward fast, then fading"),
'shadow':("pixel art a shadow dash: black and deep violet smoky streaks with two small white glints, a ghostly after-image trail, no character","the shadow streaking forward, smearing into smoke, then dissolving"),
'smoke':("pixel art a thick cloud of grey and black smoke puffing up in rolling billows with a few sparks, no character","the smoke puffing up and billowing outward, then thinning away"),
'drain':("pixel art a life-drain: dark red and black wisps of energy streaming in a spiral toward a centre point, small glowing motes, no character","the dark wisps spiralling inward into the centre, then a small flash and fade"),
'wind':("pixel art swirling wind: pale white and green curved gust lines spiralling with a few small leaves, no character","the gusts spiralling and sweeping across, leaves whirling, then fading"),
'whirl':("pixel art a spinning whirlwind of blades: a bright white and silver ring of curved slash lines swirling around an empty centre with motion streaks, no weapon, no character","the ring of slashes spinning fast around the centre, then fading to sparks"),
'splash':("pixel art a splash of water: a blue and white wave crest bursting upward with flying droplets, no character","the wave crest bursting up and crashing down in droplets, then fading"),
'mana':("pixel art mana gathering: blue and white sparkles and a thin ring drawn inward into a glowing blue orb, no character","the sparkles streaming inward into the orb, which pulses, then fades"),
'poison':("pixel art a poison cloud: green and purple bubbling venom splash with drips and toxic bubbles, no character","the venom splashing out and bubbling, drips falling, then fading"),
'claw':("pixel art three parallel claw slash marks in bright red and white, tapering, with sparks, no hand, no beast, no character","the three claw marks slashing across one after another, then fading"),
'quake':("pixel art a big jagged crack splitting open across the ground, bright orange glow inside the crack, with chunks of grey rock flying up and a dust cloud, side view, no block, no tiles, no character","the crack splitting open fast with rocks flying up, then settling in dust"),
'volley':("pixel art a fan of many arrows flying forward in a spread with pale silver streaks, no character","the arrows flying forward in a spread and landing")
}
mode=sys.argv[1];keys=sys.argv[2:] if len(sys.argv)>2 else list(P)
os.makedirs('art/pixellab-skillfx/raw/b2',exist_ok=True)
for k in keys:
    if mode=='still':
        r=A.call('create_image_pixflux',{"description":P[k][0],"width":64,"height":64,"no_background":True,"color_image_base64":b64(pal),"outline":"lineless","shading":"medium shading","detail":"medium detail","seed":31})
        J.setdefault(k+'_still',[]).append(A.field(r,'job_id'))
    else:
        f=Image.open(f'art/pixellab-skillfx/raw/b2/{k}_still.png').convert('RGBA')
        r=A.call('animate_image',{"action":P[k][1],"frame_count":8,"first_frame_base64":b64(f),"no_background":True,"seed":5})
        J.setdefault(k+'_anim',[]).append(A.field(r,'job_id'))
    json.dump(J,open(jf,'w'));print(k,mode,[l for l in r.split('\n') if 'cost' in l][:1],flush=True)
