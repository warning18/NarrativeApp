"""Descent icons: 4 map node icons (16 px, pixen), 7 foe icons (32 px, dark recipe), 2 weather sprites (16 px pixen), 1 gen each. python3 art/pixellab-descent/gen2.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
NB="pixel art game icon, a bold simple silhouette with a thick near-black outline, flat colours, ink look, muted dark green and grey with one amber accent, one clear object filling the frame, no text, centred, "
NODE={
'hazard':NB+"a thorny green vine with sharp thorns curling over a cracked stone, danger",
'boss':NB+"a pale stone mask with empty eyes, wearing a crown of dark green leaves",
'descent':NB+"a short spiral stone stair going down with a downward arrow, pale grey and amber",
'fork':NB+"a path splitting in two like a Y, two branches, pale grey road on dark green",
}
M="grim dark fantasy chibi pixel art, worn and weathered, ominous mood, muted desaturated colours, deep black shadows, heavy chunky silhouette, thick dark outline, one strong rim light of "
B="a chibi bust portrait, head and shoulders, big head, "
FOE={
'howler':M+"dull amber, "+B+"a pack of three howler monkeys with open mouths, dark fur and green leaves in their hair",
'jaguar':M+"dull amber, "+B+"a prowling jaguar head with spotted dark fur and pale eyes, jungle leaves around",
'strangler_fig':M+"dark green, "+B+"a strangler fig tree creature, a face in twisted roots, thick roots like arms",
'moss_warden':M+"dark green, "+B+"a hooded stone warden covered in thick moss, glowing pale eyes, ruin armour",
'stone_sentinel':M+"cold grey, "+B+"a tall stone sentinel with a blank helmet face, cracked grey stone armour, vines on it",
'waking_finger':M+"dull amber, "+B+"a huge stone finger of a giant rising from the ground, cracked, with a glowing amber crack and moss",
'gardener':M+"dark green, "+B+"an old hunched gardener in a root-woven hooded robe, a long beard of roots, a small amber lantern, a watering can, solemn and kind",
}
WEA={
'spore':NB+"a tiny cluster of pale green glowing spores floating, soft, very small",
'drip':NB+"a single water drop falling, pale blue-grey, with a small highlight",
}
NODE['descent']=NB+"a stone stair going down in pale grey steps seen from the side, and a big bold arrow pointing down"
FOE['jaguar']=M+"dull amber, "+B+"the front of a jaguar's head, golden fur with black rosette spots, green eyes, jungle leaves around"
FOE['waking_finger']=M+"cold grey, "+B+"one giant grey stone finger pointing up out of the ground, cracked, with a thin glowing amber crack and moss, nothing else"
WEA['spore']=NB+"three tiny pale green glowing specks floating, only specks, no creature, no face, no body"
WEA['drip']=NB+"a single blue-grey teardrop-shaped water drop with a small highlight, nothing else, no face, no body"
FOE['jaguar']=M+"dull amber, "+B+"the front of a black jaguar's head, very dark fur with faint darker rosette spots, glowing yellow-green eyes, menacing, dark jungle leaves around"
FOE['waking_finger']=M+"cold grey, "+B+"a colossal grey stone finger of a giant rising out of the ground and bending slightly as if waking, a big knuckle and a fingernail of stone, cracks, moss on the knuckle, a thin glowing amber crack, carved like a giant stone hand"
FOE['howler']=M+"dull amber, "+B+"a single howler monkey seen from the front, head thrown back with a wide open howling mouth, black fur and a dark red-brown beard, wild and menacing, dark jungle leaves, not an ape"
FOE['waking_finger']=M+"cold grey, a giant stone finger rising from the earth, cracked, with moss, one tall rounded stone column with a knuckle line, a thin amber glow in a crack, "
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def main():
    jf='art/pixellab-descent/jobs2.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else [];seed=int(sys.argv[2]) if len(sys.argv)>2 else 301
    dark=Image.open('art/pixellab-icons-v2/palette_dark_forced.png').convert('RGBA')
    def go(key,tool,a):
        r=A.call(tool,a);jobs.setdefault(key,[]).append(A.field(r,'job_id'));print(key,jobs[key][-1],flush=True);json.dump(jobs,open(jf,'w'))
    for k,t in NODE.items():
        if not only or 'node_'+k in only:go('node_'+k,'create_image_pixen',{"description":t,"width":16,"height":16,"no_background":True,"outline":"single color black outline","detail":"low detail","seed":seed})
    for k,t in FOE.items():
        if not only or 'foe_'+k in only:go('foe_'+k,'create_image_pixflux',{"description":t+", game icon, no text, centred","width":32,"height":32,"no_background":True,"color_image_base64":b64(dark),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
    for k,t in WEA.items():
        if not only or 'wea_'+k in only:go('wea_'+k,'create_image_pixen',{"description":t,"width":16,"height":16,"no_background":True,"outline":"single color black outline","detail":"low detail","seed":seed})
if __name__=='__main__':main()
