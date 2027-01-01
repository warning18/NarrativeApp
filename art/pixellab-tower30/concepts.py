"""14 concept sketches for the Tower, create_image_pixen 180x320, one try each, 2 gens each (cap 28). python3 concepts.py <n> ..."""
import subprocess,json,re,sys
BASE=("Pixel art background plate, portrait, thin or no outline, realistic proportions, small irregular masonry, ancient cracked worn stone half swallowed by roots and dust, depth by haze, a few tones per material, no smooth gradient, mood mystic and eerie but also splendid and majestic, the scale of a tower thousands of years old that is impossibly huge. "
"One small iron cage lantern with a warm flame and one thin thread of pale far light, light from the upper left, palette from warm near-black to pale gold, no banners, no carpets, no text, no person, no creature. "
"The camera stands just above the near edge of a flat floor that runs away from the bottom edge; the free flat empty floor reaches up to about 47 percent of the height and is wide enough for three figures; the main things are in the middle 160 columns of 180. ")
S={1:"A crushing passage: a crack between two colossal stone blocks only a shoulder wide, roots gripping the stone, the walls touching both sides of the picture, near-black, one light far ahead at the end.",
2:"A low crypt with a heavy low ceiling and hundreds of small niches in the walls, half-buried stone faces in the walls, eerie, near-black, a few small lanterns.",
3:"The foot of the tower seen from a ledge: a pillar as wide as a city rising into the dark, tiny lanterns on it, a huge panorama, the ledge is the flat floor.",
4:"Black still water under a sunken cathedral, tall columns doubled by their reflection, pale gold light, majestic, a flat stone landing at the water's edge.",
5:"A narrow pipe-like stone tunnel, water to the ankles on a flat floor, walls close on both sides, a round pale light at its end, crushing.",
6:"An endless hall of kneeling stone giants in two rows, the flat floor between their hands, splendid and eerie, far end lost in haze.",
7:"A library or ossuary wall rising out of sight on both sides, ladders as thin as threads, vertigo, a flat reading floor between the walls.",
8:"An abyss seen from a wide landing: bridges crossing at every height, hundreds of lit windows on the shaft walls, mist below.",
9:"A tiny maintenance ledge against a wall without end, void on one side, pressure by emptiness, a narrow flat stone walkway.",
10:"A broken balcony above a sea of clouds, other dead towers on the horizon, a low gold sun, the great panorama, a flat broken stone floor.",
11:"A colossal face carved in the outer wall, half eroded, the flat path passing by its mouth, mystic.",
12:"A white-gold nave open to the stars, dust in the beams of light, majestic, a wide flat pale floor.",
13:"A huge ring or broken halo of stone hanging over the floor, pale light inside it, sacred and unsettling, a wide flat floor.",
14:"A bonfire: a small safe warm alcove with a fire on the flat floor, opening onto one of the giant views far below, the fire is the only warm light."}
for n in map(int,sys.argv[1:]):
    a={"description":BASE+S[n],"width":180,"height":320,"no_background":False,"view":"high top-down","outline":"lineless","detail":"highly detailed","seed":7}
    o=subprocess.run(['python3','tool/pixellab_client.py','call','create_image_pixen',json.dumps(a)],capture_output=True,text=True).stdout
    j=re.search(r'job_id"?: "?([0-9a-f-]{36})',o);print(n,j.group(1) if j else o[:300],flush=True)
