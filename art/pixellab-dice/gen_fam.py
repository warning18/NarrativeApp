"""12 base material plates for the die faces, 48x48, Apollo forced, 1 gen each. python3 art/pixellab-dice/gen_fam.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
B="pixel art flat material texture filling the whole square, seen from above, dark fantasy, muted colours, hand-inked dark outlines, no border, no frame, no symbol, no text, the middle plain and calm with low contrast and detail only toward the edges, absolutely no dots, no round spots, no orbs, no circles, no studs, "
K={
'stone':B+"grey-brown cut stone blocks with thin dark mortar lines",
'iron':B+"dark steel plate with faint brushed scratches and thin seam lines",
'wood':B+"dark oak wood with long grain lines",
'bone':B+"pale worn bone with hairline cracks",
'glass':B+"dark blue-green frosted glass with thin veins",
'bronze':B+"dim bronze metal with faint engraved lines",
'wax':B+"dull amber candle wax with soft melted drip lines",
'lacquer':B+"near-black lacquer with a faint grey brush sheen",
'fur':B+"black and white short fur strokes",
'silver':B+"dull silver metal with one curved engraved line",
'mud':B+"murky green-brown mud with thin reed strokes",
'bamboo':B+"olive green bamboo with vertical stems and thin joint lines",
}
K.update({
'glass':B+"a smooth flat dark blue-green glass surface crossed by thin straight crack lines, nothing round",
'lacquer':B+"a smooth flat glossy black lacquered surface with only a few thin grey straight brush lines, nothing round",
'fur':B+"short parallel black and white streaks like ink hair strokes, flat and smooth, nothing round",
})
def main():
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(K);seed=int(sys.argv[2]) if len(sys.argv)>2 else 81
    pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA');b=io.BytesIO();pal.save(b,'PNG');p64=base64.b64encode(b.getvalue()).decode()
    jf='art/pixellab-dice/jobs_fam.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    for k in only:
        r=A.call('create_image_pixflux',{"description":K[k],"width":48,"height":48,"no_background":False,"color_image_base64":p64,"outline":"lineless","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
