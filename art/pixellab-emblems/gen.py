"""Tower card emblems 96x64: img2img from today's vignette (init), the cards' five ink colours forced. python3 art/pixellab-emblems/gen.py <key[:seed[:strength]]> ..."""
import sys,json,io,base64,os
sys.path.insert(0,'art/pixellab-backgrounds');import batchA_gen as A
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
pal=Image.open('art/pixellab-emblems/ink5_palette.png').convert('RGBA')
T='assets/visuals/tower_cards/'
S="pixel art vignette, a single bold black emblem with red accents drawn on a flat cream ground with a khaki diagonal shadow, only cream, khaki, black, dark slate and red, flat shapes, centred, no text, "
P={'skill':(T+'skill_none.png',S+"a new skill symbol: a bold black quill pen planted in a round red ink drop, the nib pointing down, simple and iconic"),
'upgrade':('art/pixellab-emblems/raw/skill_1.png',S+"the same black quill in a red ink drop symbol, with three bold red upward pointing chevron arrows (^ ^ ^) stacked above it"),
'gear':(T+'loot_equipment.png',S+"a big bold black blacksmith anvil seen from the side with a glowing red hot sword blade lying on top of it, simple and iconic"),
'bundle':(T+'loot_item.png',S+"two potion flasks standing side by side, a round red flask and a tall slender black flask with a cork, no scroll"),
'spell':(T+'loot_item.png',S+"a single rolled up parchment scroll tied with a red ribbon and a red wax seal, no flask")}
P['spell2']=(T+'loot_item.png',S+"one very large rolled parchment scroll filling the whole picture, drawn big and bold in black and cream and khaki, tied with a thick red ribbon and a red wax seal in the middle, no flask, no other object")
P['gear2']=(T+'loot_equipment.png',S+"a very large black blacksmith anvil seen in profile from the side filling the picture, with a black hammer resting on top of it, a red glow on the anvil face, no sword, no floor tile, no base")
P['skill_a']=(T+'skill_none.png',S+"a bold black clenched fist raised up in front of a red round rune circle with a few rune marks, filling the picture")
P['skill_b']=(T+'skill_none.png',S+"a bold black open book of techniques seen from the front with a red ribbon bookmark and red diagram marks on its pages, filling the picture")
P['skill_c']=(T+'skill_none.png',S+"a bold black gloved hand gripping a short sword held upright in a fighting stance, a red circle behind it, filling the picture")
P['gear3']=(T+'loot_equipment.png',S+"a flat side-on profile silhouette of a huge black blacksmith anvil with its long pointed horn on the left and flat top, a black hammer lying across the top, a red glow along the top face, seen exactly from the side not from above, filling the width of the picture, no sword")
P['spell3']=(T+'loot_item.png',S+"a huge rolled parchment scroll seen straight on lying horizontally and stretching across the whole width of the picture from edge to edge, cream paper with dark edges, a thick red ribbon and red wax seal in the middle")
P['skill_a2']=(T+'skill_none.png',S+"a very large bold black clenched fist raised up filling most of the picture height, in front of a big red rune circle with rune marks")
P['gear4']=(T+'loot_equipment.png',S+"a flat side-on profile silhouette of a huge black blacksmith anvil with its pointed horn on the left, and a large black blacksmith hammer clearly visible leaning against the front of the anvil with its head up on the anvil top, a red glow on the top face, filling the picture, no sword")
P['spell4']=(T+'loot_item.png',S+"one huge rolled parchment scroll seen from the front, standing diagonally, filling the whole picture, the paper drawn in solid KHAKI tan with a thick black outline and black shadow, bound with a thick red ribbon and a red wax seal, the paper is not cream")
P['up_book']=('art/pixellab-emblems/raw/skill_b_0.png',S+"the same open technique book seen from the front with red marks, with three very bold red upward pointing chevron arrows (^ ^ ^) stacked above it, big and clearly visible, black and red")
P['stat_hand']=(T+'stat_point.png',"pixel art vignette filling the picture, in only cream, khaki, black, dark slate and red, a bold black gloved hand gripping a sword upright in the centre in front of a red disc, a dark slate web of radiating lines around it like the original, a small red plus sign + beside the hand, flat shapes, no text")
P['gear5']=(T+'loot_equipment.png',S+"a large black anvil in profile with a big black blacksmith hammer lying on top of it, the hammer head very large, clearly readable with a red handle, resting flat on the anvil top, filling the picture, a red glow on the anvil face")
P['spell5']=('art/pixellab-emblems/raw/spell4_0.png',S+"a large khaki parchment scroll with curled ends, rows of red and black writing lines and small runes on the paper, shading on the curls, a red ribbon and wax seal, black outline, filling the picture")
P['up_book2']=('art/pixellab-emblems/raw/skill_b_0.png',S+"a black open technique book with red marks seen from the front in the lower half of the picture, and ABOVE the book in the upper half three huge bold red chevron arrows pointing up (^) stacked vertically, clearly separate from the book")
P['stat_hand2']=('art/pixellab-emblems/raw/skill_c_0.png',"pixel art vignette filling the picture, in only cream, khaki, black, dark slate and red, a bold black gloved hand gripping a sword upright in front of a red disc, a dark slate web of radiating lines in the background, a bold red plus sign + at the right, flat shapes, no text")
P['spell6']=('art/pixellab-emblems/raw/spell5_0.png',S+"a very large khaki parchment scroll with curled ends filling the whole picture edge to edge, many rows of red and black writing lines and small runes, shaded curls, a red ribbon and wax seal, black outline")
P['stat3']=(T+'stat_point.png',"pixel art vignette, only cream, khaki, black, dark slate and red, a large black spider web of radiating lines and rings filling the picture, and in the middle a red disc with a bold black gloved hand gripping a short sword pointing up, flat shapes, no text")
P['up3']=('art/pixellab-emblems/raw/skill_b_0.png',S+"a black open technique book with red marks at the bottom of the picture, and floating above it a tall stack of three huge solid red upward arrows (^), each a bold red chevron, the arrows twice as big as before")
P['gear6']=('art/pixellab-emblems/anvil_ref_init.png',S+"a classic blacksmith anvil silhouette in profile, solid black, with the horn on the left, a flat top, a narrow waist and a wide foot, and a sledge hammer floating above it tilted down to the right, with a long brown khaki handle and a solid black head, simple and bold, no glow, no extra marks")
P['up4']=('art/pixellab-emblems/raw/skill_b_0.png',S+"a black open technique book with red marks, and above the book ONE single clean red upward arrow with a straight shaft and one triangular arrowhead, bold and simple")
P['spell7']=('art/pixellab-emblems/raw/spell5_0.png',S+"the same khaki parchment scroll with curled ends and rows of red and black writing lines, black outline, red ribbon, but with the middle of the paper holding only writing lines and no seal and no emblem and no shield")
P['up5']=('art/pixellab-emblems/raw/up3_0.png',S+"the same open book with ONE single simple red upward arrow above it, a straight red shaft with one triangular arrowhead, nothing ornate, no stacked chevrons")
P['spell8']=('art/pixellab-emblems/raw/spell5_0.png',S+"a khaki parchment scroll with curled ends and many rows of red and black writing lines covering the paper, a red ribbon at the bottom, black outline, absolutely no seal, no shield, no emblem in the middle")
P['gear7']=('art/pixellab-emblems/raw/gear6_0.png',S+"a classic black anvil silhouette in profile with a sledge hammer floating above it tilted down to the right, the hammer handle long and khaki tan coloured (not red), the head solid black, simple and bold")
P['up6']=(T+'skill_none.png',S+"a black open technique book with a red ribbon seen from the front in the lower half of the picture, and above it in the upper half ONE single big plain red arrow pointing straight up made only of a thick straight shaft and a triangle head, flat and simple")
P['spell9']=(T+'loot_item.png',S+"a khaki parchment scroll with curled ends seen from the front, covered with many rows of red and black writing lines and nothing else, a red ribbon at the bottom, thick black outline, the middle of the paper holds only text lines, no seal, no shield, no symbol")
jf='art/pixellab-emblems/jobs.json';J=json.load(open(jf)) if os.path.exists(jf) else {}
for arg in sys.argv[1:]:
    k,*rest=arg.split(':');seed=int(rest[0]) if rest else 17;st=int(rest[1]) if len(rest)>1 else 100
    ip,desc=P[k];args={}
    if st>0:args={"init_image_base64":b64(Image.open(ip).convert('RGBA')),"init_image_strength":st}
    r=A.call('create_image_pixflux',{"description":desc,"width":96,"height":64,"no_background":False,**args,"color_image_base64":b64(pal),"outline":"lineless","shading":"flat shading","detail":"medium detail","seed":seed})
    J.setdefault(k,[]).append(A.field(r,'job_id'));json.dump(J,open(jf,'w'));print(k,seed,st,[l for l in r.split('\n') if 'cost' in l or 'rror' in l],flush=True)
