"""Tower 30-floor set, test: zones 1 (Roots) and 4 (Great Shaft), pro and pixen. python3 gen.py"""
import subprocess,json,re,sys
BASE=("Pixel art background plate, portrait, thin dark outline only where needed, small irregular masonry blocks three to four pixels high, realistic proportions, depth by soft haze, a few tones per material, no smooth gradient. "
"The view is from a point just above the near edge of one long continuous flat floor of the same stone that runs straight away from the bottom edge to a far place about 59 percent down from the top, strong one-point perspective, a wide floor: at the far standing place the clear empty flat floor is still about two thirds of the picture width, the whole foreground is plain empty floor, nothing in the foreground, no camera, no person, no creature, no object in front, no text, no banners, no cloth. "
"One building stone: cool grey-blue irregular stone. Iron cage lanterns with a small warm yellow-orange flame, each about five by eight pixels, light from the upper left. One thin vertical thread of pale light falling far away. ")
Z={'z1':BASE+"The Roots: a low wide vaulted cellar hall under huge foundations, thick low arches, iron pipes along the walls, a tall narrow door far away, a glow of pale light through an iron grating far above, the darkest plate of all, near-black warm shadows, a few warm lanterns.",
'z4':BASE+"The Great Shaft: a wide stone bridge deck over a bottomless dark shaft, low plain parapets, hundreds of tiny lit windows on the far shaft walls fading in haze, one thin line of pale light falling through the shaft beside the bridge, cold blue haze."}
APOLLO="172038 253A5E 3C5E8B 4F8FBA 73BED3 A4DDDB 19332D 25562E 468232 75A743 A8CA58 D0DA91 4D2B32 7A4841 AD7757 C09473 D7B594 E7D5B3 341C27 602C2C 884B2B BE772B DE9E41 E8C170 241527 411D31 752438 A53030 CF573C DA863E 1E1D39 402751 7A367B A23E8C C65197 DF84A5 090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9 F2C14E FFF6E0".split()
def run(tool,args):
    out=subprocess.run(['python3','tool/pixellab_client.py','call',tool,json.dumps(args)],capture_output=True,text=True).stdout
    m=re.search(r'job_id"?: "?([0-9a-f-]{36})',out);return (m.group(1) if m else None),out
if __name__=='__main__':
    which=sys.argv[1];z=sys.argv[2];seed=int(sys.argv[3]) if len(sys.argv)>3 else 3
    if which=='pro':
        j,o=run('create_image_pro',{"description":Z[z],"width":180,"height":320,"no_background":False,"palette":['#'+h for h in APOLLO],"palette_name":"Apollo","seed":seed})
    else:
        j,o=run('create_image_pixen',{"description":Z[z],"width":180,"height":320,"no_background":False,"view":"high top-down","outline":"selective outline","detail":"medium detail","seed":seed})
    print(which,z,seed,j);print(o[:600] if not j else '')
