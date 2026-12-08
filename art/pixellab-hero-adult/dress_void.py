"""Dress the approved voidkin warrior (south) in the other 4 callings: img2img, hero palette, 48 px, 1 gen each. python3 art/pixellab-hero-adult/dress_void.py <calling> <seed> <strength>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
c,seed,st=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
CALL={
'mage':"wearing a plain long dark navy cloth robe down to the feet with a leather belt and wide sleeves, holding a tall wooden staff in one hand with a violet glowing orb at its top, a mage",
'rogue':"wearing a plain dark brown leather jerkin and a dark hood pulled up over the hair, dark trousers, a long thin steel dagger held in one hand pointing down, a rogue",
'cleric':"wearing a plain grey cloth tabard over a dark tunic with a small pale holy symbol on the chest, black hair, holding a short wooden mace with a round iron head in one hand, a cleric",
'ranger':"wearing a plain dark green-brown hooded cloak over a leather tunic, a big wooden longbow held in one hand and a quiver of arrows on the back, a ranger",
}
src=Image.open('art/pixellab-hero-adult/voidkin_warrior/south.png').convert('RGBA');pal=Image.open('art/pixellab-icons-v2/palette_forced.png').convert('RGBA')
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
d=f"pixel art chibi hero, front view, a voidkin with a solid black face, two small clear white eyes, pointed ears, long black hair, a small violet cross mark on the forehead, no horns, {CALL[c]}, same body, face and art style as the init image, same palette and size, clean dark outline, no background"
r=A.call('create_image_pixflux',{"description":d,"width":48,"height":48,"no_background":True,"view":"low top-down","init_image_base64":b64(src),"init_image_strength":st,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"basic shading","detail":"medium detail","seed":seed})
jf='art/pixellab-hero-adult/jobs_void.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(c+'_dress',[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(c,J[c+'_dress'][-1])
