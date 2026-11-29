"""Tower art set: 6 foe icons (dark recipe, init from their character where one exists), 8 pictorial 24 px glyphs (Apollo), 3 event vignettes (cut paper). 1 gen each: python3 art/pixellab-tower-set/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');sys.path.insert(0,'art/pixellab-icons-v2');import batchA_gen as A
import darksnap
from PIL import Image
M="grim dark fantasy chibi pixel art, worn and weathered, ominous mood, muted desaturated colours, deep black shadows, heavy chunky silhouette, thick dark outline, one strong rim light of "
B="a chibi bust portrait, head and shoulders, big head, "
ICON={ # id: (init source or None, prompt)
'claimant_morrow':('art/pixellab-enemies2/raw/claimant_morrow/Idle/rotations/west.png',M+"ember gold, "+B+"a grey-haired old claimant in red and steel plate armour with a high collar, a hard face"),
'wreck_scavenger':('assets/visuals/fighters/wreck_scavenger_idle_west.png',M+"sickly green, "+B+"a wreck scavenger in a hood and a mask with goggles and armour plates, a rope over the shoulder"),
'knell_keeper':('art/pixellab-chars3/raw/knell_keeper/Idle/rotations/west.png',M+"void violet, "+B+"an undead keeper in a dark violet hood with a skull face, a belt of bell tongues and a small bell"),
'purifier_vell':('art/pixellab-chars5/raw/purifier_vell/Idle/rotations/west.png',M+"ember gold, "+B+"a purifier in a soot-black hood and round glass goggles, a lit torch in each hand"),
'glass_shepherd':('art/pixellab-chars3/raw/glass_shepherd/Idle/rotations/west.png',M+"void violet, "+B+"a tall faceless figure made of teal glass and sand with a long crook staff, glowing white eyes"),
'brine_jack':(None,M+"cold blue, "+B+"a rough wreck-wright sailor with a salt-crusted beard, a knitted cap and a rope-wrapped harpoon, brine dripping"),
}
GB="pixel art game icon glyph, a bold simple silhouette, thick near-black outline, flat colours, few details, mostly dark ink and light paper tones with one strong spot colour of "
GLYPH={
'setback':GB+"red: a cracked stone step with a big downward arrow, falling",
'shortcut':GB+"orange: a short winding stair going up to a small doorway with an arrow",
'rival':GB+"red: two crossed swords with a spark where they meet",
'merchant':GB+"gold: a small cloth purse with a coin and a striped awning above",
'bargain':GB+"teal: a pair of balance scales, one pan lower",
'parley':GB+"blue: a white flag on a short pole, waving",
'parley2':GB+"blue: a big wide white flag filling most of the glyph on a thick short pole, two hands clasped below it",
'boon':GB+"gold: a bright star with small sparkles around it",
'heat':GB+"orange: a single flame with a hot core",
}
CP="cut paper, shapes cut from black paper on cream paper, strong hard shadows, very simple bold flat shapes, flat colours of black, dark navy, cream, beige shadow and one deep red only, no text, no letters, no people, no animals, no creatures, exactly the objects named and nothing else, an extreme close-up, the objects very large and cropped by the frame edges so they fill the whole frame edge to edge, "
EVENT={
'rival':CP+"mostly black and dark navy with red accents, two huge crossed sabres over a thick red ring painted on a stone floor",
'setback':CP+"mostly black and dark navy with red accents, a huge cracked stone stair step breaking away with a thick red downward arrow",
'shortcut2':CP+"mostly bright cream and beige with black outlines, only a narrow stone doorway with a short stair going up inside it and one big red arrow pointing up the stair, no plants, no leaves, no flowers",
'shortcut':CP+"mostly bright cream and beige with black outlines, a narrow doorway in a stone wall with a short stair going up and a red arrow pointing in",
}
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def bust(path):
    im=Image.open(path).convert('RGBA');im=darksnap.snap(im,0,False);bb=im.getbbox();im=im.crop(bb);im=im.crop((0,0,im.width,max(int(im.height*.55),8)))
    s=min(30/im.width,30/im.height);im=im.resize((max(1,round(im.width*s)),max(1,round(im.height*s))),Image.NEAREST)
    c=Image.new('RGBA',(32,32),(0,0,0,0));c.alpha_composite(im,((32-im.width)//2,(32-im.height)//2));return c
dark=Image.open('art/pixellab-icons-v2/palette_dark_forced.png').convert('RGBA');apollo=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
jf='art/pixellab-tower-set/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else []
seed=int(sys.argv[2]) if len(sys.argv)>2 else 71
def go(key,args):
    r=A.call('create_image_pixflux',args);jobs.setdefault(key,[]).append(A.field(r,'job_id'));print(key,jobs[key][-1],flush=True);json.dump(jobs,open(jf,'w'))
for k,(src,t) in ICON.items():
    if only and 'icon_'+k not in only:continue
    a={"description":t+", game icon, no text, centred","width":32,"height":32,"no_background":True,"color_image_base64":b64(dark),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed}
    if src: a["init_image_base64"]=b64(bust(src));a["init_image_strength"]=110
    go('icon_'+k,a)
for k,t in GLYPH.items():
    if only and 'glyph_'+k not in only:continue
    go('glyph_'+k,{"description":t+", game icon, no text, centred","width":32,"height":32,"no_background":True,"color_image_base64":b64(apollo),"outline":"single color black outline","shading":"flat shading","detail":"medium detail","seed":seed})
for k,t in EVENT.items():
    if only and 'event_'+k not in only:continue
    go('event_'+k,{"description":t,"width":96,"height":64,"no_background":False,"outline":"lineless","shading":"flat shading","detail":"low detail","seed":seed})
