"""Pre-fight pixel pieces (UX-2): button and plaque tries (pixflux, Apollo) and 9 effect icons (pixen 32x32, downscaled to white 16 px masks by code). python3 art/pixellab-prefight2/gen.py <key> <seed>"""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-stats/apollo_forced.png').convert('RGBA')
I="pixel art game icon, a single bold symbol in solid white on a transparent background, thick simple shapes readable at 16 pixels, no outline colour, no text, "
D={'button':("pixel art, a red enamel button plate seen from the front, bevelled: light red highlight along the top and left edges, dark red shadow along the bottom and right edges, a near-black 2 pixel outline, flat plain red centre, no text, no icon","48x48",'flux'),
'plaque':("pixel art, a thin pixel frame plaque in plain light grey with a small round stud at each of the four corners and a notch, transparent hollow centre, flat, no text","32x32",'flux'),
'doctrine':(I+"a single teardrop ink stain with a small splash","32x32",'pixen'),
'ambush':(I+"a skull seen from the front","32x32",'pixen'),
'elite':(I+"a five-pointed star with a small crown shape above","32x32",'pixen'),
'hex':(I+"a magic sigil: a circle with a triangle and small rune marks inside","32x32",'pixen'),
'affix':(I+"a small four-pointed spark star","32x32",'pixen'),
'weather':(I+"a fluffy cloud","32x32",'pixen'),
'storm':(I+"a lightning bolt","32x32",'pixen'),
'heat':(I+"a single flame","32x32",'pixen'),
'terrain':(I+"a hill with a small peak and a smaller hill beside it","32x32",'pixen')}
k,seed=sys.argv[1],int(sys.argv[2]);d,sz,mode=D[k];w,h=map(int,sz.split('x'))
if mode=='flux':r=A.call('create_image_pixflux',{"description":d,"width":w,"height":h,"no_background":True,"color_image_base64":b64(pal),"outline":"single color black outline","shading":"medium shading","detail":"low detail","seed":seed})
else:r=A.call('create_image_pixen',{"description":d,"width":w,"height":h,"no_background":True,"outline":"lineless","detail":"low detail","seed":seed})
jf='art/pixellab-prefight2/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,[l for l in r.split('\n') if 'cost' in l or 'rror' in l])
