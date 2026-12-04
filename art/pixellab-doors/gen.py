"""Tower door icons with PixelLab: create_image_pixen 24x24, 1 gen each. python3 art/pixellab-doors/gen.py [ids] [seed]"""
import sys,json,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
B="pixel art game icon, a bold simple silhouette with a thick near-black outline, flat colours, ink look, one clear object filling the frame, no text, centred, "
P={
'event':B+"a large white question mark, cream white with a dark shadow",
'market':B+"a round gold coin seen from the front with a raised rim and a small stamp in the middle, gold and dark yellow",
'rest':B+"a small campfire, two crossed brown logs under an orange and yellow flame",
'elite':B+"a red skull with dark eye sockets and a few teeth, deep red",
'event2':B+"a bold chunky question mark filling the whole icon, bright cream white, thick black outline",
'market2':B+"a gold coin, a round disc with a thick darker rim and a bright highlight, filling the whole icon",
'rest2':B+"a campfire, a bright orange and yellow flame on two brown logs, filling the whole icon",
'elite2':B+"a bold chunky red skull front view, big round skull with two black eye holes and a nose hole and a row of teeth, filling the whole icon",
}
S16="a simple icon, few colours, low detail, bold silhouette, thick near-black outline, flat colours, no text, centred, "
P16={'shrine16':S16+'a small stone shrine altar with a bright white candle flame on top and a pale blue glow','cache16':S16+'a small closed wooden treasure chest with gold bands and a gold lock','shrine2_16':S16+'a tiny stone shrine, a grey stone block with a tall white candle burning on it, pale glow','cache2_16':S16+'a small brown treasure chest with a round lid and gold corners','event16':S16+'a bold white question mark with a dot','market16':S16+'a gold coin, a round disc with a darker rim','rest16':S16+'a small campfire, orange flame on two brown logs','elite16':S16+'a red skull with two dark eye holes'}
P16.update({
'ambush2_16':S16+'a bold black sword blade pointing down with a bright red slash mark crossing it, large and simple','storm2_16':S16+'a dark grey storm cloud with a bright yellow zigzag lightning bolt coming out of the bottom of the cloud, no handle, no umbrella','affix2_16':S16+'a flat square stone rune tablet with a glowing orange rune mark in the middle','boss16':S16+'a small gold crown with three points and a red gem',
'warden16':S16+'a round iron shield with a thick steel rim and a central boss, grey and dark blue',
'ambush16':S16+'a black dagger striking downward with a red burst around its point',
'hex16':S16+'a glowing violet hexagram, a six-pointed star in a circle, a rune',
'affix16':S16+'a glowing orange rune stone with a small bright spark above it',
'weather16':S16+'a pale grey cloud with three blue raindrops falling',
'storm16':S16+'a dark grey storm cloud with a bright yellow lightning bolt',
'heat16':S16+'a bold red and orange flame with a bright yellow core, large',
})
P16.update({
'gear2_16':S16+'a steel knight helmet front view, grey metal with a T-shaped dark visor opening','leave2_16':S16+'a big bold white arrow pointing right coming out of a dark open doorway','warning2_16':S16+'a bright yellow triangle with a thick black exclamation mark, a tall black bar and a black dot, in the middle','fuse2_16':S16+'two big gold rings overlapping, thick rings with empty centres','gear16':S16+'a steel knight helmet, grey with a dark visor slit and a small red plume',
'skill16':S16+'a bright blue-white magic star burst with four sharp points and small sparks',
'fuse16':S16+'two golden rings linked together like chain links',
'stat16':S16+'a bold red five-pointed star inside a thin dark circle',
'timer16':S16+'a wooden hourglass with golden sand in it',
'history16':S16+'a round clock face with a curved arrow going back counterclockwise around it',
'leave16':S16+'an open wooden door with a bright white arrow pointing out of it',
'warning16':S16+'a yellow warning triangle with a black exclamation mark',
'dice16':S16+'a white six-sided die seen at an angle with black pips',
})
jf='art/pixellab-doors/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
def main():
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else ['event','market','rest','elite']
    seed=int(sys.argv[2]) if len(sys.argv)>2 else 131
    for k in only:
        sz=16 if k.endswith('16') else 24;txt=P16[k] if k.endswith('16') else P[k]+', game icon'
        r=A.call('create_image_pixen',{"description":txt,"width":sz,"height":sz,"no_background":True,"outline":"single color black outline","detail":"low detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
