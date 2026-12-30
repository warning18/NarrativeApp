"""New skills (rain of arrows, pillar of fire, saint sword, ink of death, berserker's hammer): one piece per call, create_image_pixflux, 1 generation.
python3 art/pixellab-newskills/gen.py <piece> [seed]    (repo root). Logs art/pixellab-newskills/jobs.json; the receipt text is printed (read the cost line)."""
import json,subprocess,sys,base64,os,time,re
CLI=['python3','tool/pixellab_client.py','call']
TAIL=", pixel art game skill effect piece, dark 1 px ink outline, medium shading, no text, no border, no frame, no character, transparent background"
P={
 'arrow':    ("a single long wooden arrow with a steel head and green fletching, pointing straight down, a short pale speed streak above it",24,64),
 'fire_pillar':("a tall column of fire rising straight up, orange and red flames with a bright yellow core, licking tongues, narrow at the top, flat wide at the base",48,96),
 'fire_foot':("a ring of fire and glowing embers on the ground seen from the front, flat low flames spreading left and right, bright yellow core",64,32),
 'saint_sword':("a long straight sword made of pale gold and cream holy light, pointing straight down, glowing edges, small sparkles",32,96),
 'light_shafts':("three narrow soft shafts of pale gold and cream light falling straight down, fading at the bottom, a few dust motes",64,96),
 'brush':    ("a big Japanese calligraphy brush pointing down-left, bamboo handle, black ink-soaked bristles, a drop of ink on its tip",48,64),
 'ink_stroke':("one bold sweeping black brush stroke of sumi ink, dry-brush edges, a few splatters, dark violet shadows",96,48),
 'hammer':   ("a huge berserker war hammer with a heavy steel head and a wrapped dark wooden handle, held diagonally, rough and battered",48,48),
 'sparks':   ("a burst of orange and yellow sparks and tiny shards radiating outward from the centre",32,32),
}
def call(tool,args):
    return subprocess.run(CLI+[tool,json.dumps(args)],capture_output=True,text=True).stdout
def field(r,k):
    m=re.search(r'^'+k+r': (\S+)',r,re.M); return m.group(1) if m else None
if __name__=='__main__':
    k=sys.argv[1]; seed=int(sys.argv[2]) if len(sys.argv)>2 else None
    d,w,h=P[k]
    pal=base64.b64encode(open('art/pixellab-stats/apollo_forced.png','rb').read()).decode()
    args={"description":d+TAIL,"width":w,"height":h,"no_background":True,"outline":"single color black outline","shading":"medium shading","detail":"medium detail","color_image_base64":pal}
    if seed: args["seed"]=seed
    r=call('create_image_pixflux',args); print(r[:1500])
    jid=field(r,'job_id')
    log=json.load(open('art/pixellab-newskills/jobs.json')) if os.path.exists('art/pixellab-newskills/jobs.json') else []
    log.append(dict(piece=k,seed=seed,job=jid,t=time.strftime('%F %T'))); json.dump(log,open('art/pixellab-newskills/jobs.json','w'),indent=1)
