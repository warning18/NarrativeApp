"""New skills (rain of arrows, pillar of fire, saint sword, ink of death, berserker's hammer): one piece per call, create_image_pixflux, 1 generation.
python3 art/pixellab-newskills/gen.py <piece> [seed]    (repo root). Logs art/pixellab-newskills/jobs.json; the receipt text is printed (read the cost line)."""
import json,subprocess,sys,base64,os,time,re
CLI=['python3','tool/pixellab_client.py','call']
TAIL=", pixel art game skill effect piece, hard pixels, no blur, no anti-aliasing, dark 1 px ink outline, medium shading, no text, no border, no frame, no character, transparent background"
P={
 'holy_sword':("a huge straight broadsword pointing straight down, made of pale gold and white holy light, glowing cream edge, white core, a wide blade and crossguard, no hand",48,144),
 'light_grave':("one tall narrow pointed blade of holy light standing upright, pointed top, cream and pale gold with a white core, flat base",32,64),
 'brush_huge':("a calligraphy brush seen from the side held at a slant, bamboo handle at the top right, bristle tip at the bottom left loaded with black and violet ink, a drop of ink",28,110),
 'ink_stroke':("one bold horizontal sweeping sumi ink brush stroke, thick in the middle, dry-brush bristle streaks at the right end, a couple of splatter dots, black with a violet highlight",120,24),
 'hammer_huge':("a huge berserker war hammer standing head down, battered cracked steel head with rivets, long dark wooden handle wrapped with leather straps, seen from the front",96,128),
 'pillar_mid':("a flickering column of fire filling the whole canvas, orange and yellow core with red edges, vertical tongues of flame, edges at the top and bottom match so it tiles vertically",32,32),
 'pillar_base':("a burst of flames where a pillar of fire lands on the ground, wide fire licking up and out, orange and yellow core, red edges, sparks, seen from the front",56,40),

 'brush_b':("a large Japanese calligraphy brush tilted diagonally, a thick bamboo handle at the top right, a big plump round tuft of bristles at the bottom left dripping with black and violet ink, a pointed ink-wet tip",36,110),
 'pillar_mid_b':("seamless vertical texture of flames, a wall of fire filling the entire canvas from edge to edge, no ground, no tip, no empty space, orange and yellow tongues with red edges",32,32),

 'fire_col':("a tall straight pillar of fire filling the canvas from top to bottom, about 36 pixels wide, a bright white-gold core, orange sides, ragged red edges with flames flowing down and outwards at the edges, no ground, no empty top",40,160),
 'fude':("a Japanese fude calligraphy brush, a straight plain bamboo handle with a small hanging string loop at the top, a full long pointed bristle tip soaked in wet shiny black ink, black ink only, no purple, held at a slight slant",48,140),

 'sword_light':("a sword made only of light, a long tapering blade of pure white light with a soft pale gold glow, a plain thin cross of light as the guard, the glow breaks into loose glowing pixels at the edges, no metal, no grip, no ornament, pointing straight down",48,144),

 'pillar_spiral':("a straight vertical beam of white-gold fire with two thick ribbons of orange-red flame coiling around it, the ribbons have ragged licking tips, bare bright column visible between the turns, filling the canvas from top to bottom, no ground",48,160),
 'pillar_spiral2':("a thin straight vertical column of white-gold light fire, one broad deep orange-red flame ribbon spiralling around it with ragged flame tips sticking out on both sides, flames flowing, from the top edge to the bottom edge of the canvas",48,160),
}
def call(tool,args):
    return subprocess.run(CLI+[tool,json.dumps(args)],capture_output=True,text=True).stdout
def field(r,k):
    m=re.search(r'^'+k+r': (\S+)',r,re.M); return m.group(1) if m else None
if __name__=='__main__':
    k=sys.argv[1]; seed=int(sys.argv[2]) if len(sys.argv)>2 else None
    d,w,h=P[k]
    tail=TAIL if not k.startswith('sword_light') else ', pixel art game skill effect piece, hard pixels, no blur, no dark outline, no black outline, glowing light, no text, no border, no frame, no character, transparent background'
    pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
    args={"description":d+tail,"width":w,"height":h,"no_background":True,"outline":("lineless" if k.startswith("sword_light") else "single color black outline"),"shading":"medium shading","detail":"medium detail","color_image_base64":pal}
    if seed: args["seed"]=seed
    r=call('create_image_pixflux',args); print(r[:1500])
    jid=field(r,'job_id')
    log=json.load(open('art/pixellab-newskills/jobs.json')) if os.path.exists('art/pixellab-newskills/jobs.json') else []
    log.append(dict(piece=k,seed=seed,job=jid,t=time.strftime('%F %T'))); json.dump(log,open('art/pixellab-newskills/jobs.json','w'),indent=1)
