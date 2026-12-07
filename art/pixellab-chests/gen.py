"""Tower loot chests for the three pouch kinds (gear / supplies / purse): closed 64x48, the 17 ink colours forced, transparent, 1 gen each; open ones by img2img from the closed. python3 art/pixellab-chests/gen.py [ids] [seed]"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in '090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9 411D31 752438 A53030 C9C2A6 E7E1CD 28283A 8B9BA0'.split()]
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
def pal_img():
    im=Image.new('RGB',(len(PAL),1))
    for i,c in enumerate(PAL):im.putpixel((i,0),c)
    return im.resize((len(PAL)*8,8),Image.NEAREST)
B="dark pixel art game item, ink look, a treasure chest seen straight from the front, closed lid, flat bold shapes, muted colours of black, dark grey, pewter, cream and one deep red, thick dark outline, no text, no background, "
S={
'gear':B+"a sturdy black iron-bound chest with heavy pewter straps, a red shield emblem with a small anvil on the lid",
'supplies':B+"a dark wooden chest with pewter straps and a cream lock, a red potion bottle emblem on the lid",
'purse':B+"a small dark wooden coffer with a rounded lid and pewter straps, a cream coin emblem with a red centre on the lid",
}
BO="dark pixel art game item, ink look, a treasure chest seen straight from the front with its lid thrown open and tilted back showing its dark inside, a heap of glowing cream coins inside, flat bold shapes, muted colours of black, dark grey, pewter, cream and one deep red, thick dark outline, no text, no background, "
S.update({
'gear_open':BO+"a sturdy black iron-bound chest with heavy pewter straps, a red shield emblem with a small anvil on the front",
'supplies_open':BO+"a dark wooden chest with pewter straps and a cream lock, a red potion bottle emblem on the front",
'purse_open':BO+"a small dark wooden coffer with pewter straps, a cream coin emblem with a red centre on the front",
})
def main():
    jf='art/pixellab-chests/jobs.json';jobs=json.load(open(jf)) if os.path.exists(jf) else {}
    only=[x for x in sys.argv[1].split(',') if x] if len(sys.argv)>1 else list(S);seed=int(sys.argv[2]) if len(sys.argv)>2 else 1401
    for k in only:
        r=A.call('create_image_pixflux',{"description":S[k],"width":64,"height":48,"no_background":True,"color_image_base64":b64(pal_img()),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
        jobs.setdefault(k,[]).append(A.field(r,'job_id'));print(k,jobs[k][-1],flush=True);json.dump(jobs,open(jf,'w'))
if __name__=='__main__':main()
