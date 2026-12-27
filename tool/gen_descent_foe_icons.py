"""The Green Descent foes' 32x32 icons, cut from their front pictures.

Seven foes of the Descent had no icon of their own (#1948): their flag by the
fire showed a "?" and their lists drew a borrowed foe. Each icon here is the
front picture (`assets/visuals/descent/foes/<id>_south.png`, 48x48) cropped to
what is drawn, shrunk to fit 30 px, its edge kept hard (no half-clear pixel),
and centred on 32x32. The flag paints it black; the lists show its colours.

    python3 tool/gen_descent_foe_icons.py [outdir]   # then python3 tool/png8.py
"""
import sys
from pathlib import Path

from PIL import Image

FOES = [
    'descent_bone_keeper',
    'descent_caiman',
    'descent_crow_expedition',
    'descent_lantern_husk',
    'descent_leafcutters',
    'descent_relic_hunters',
    'descent_thorn_liana',
    # The jaguar had a round blob of its own (2.10.243); cut the same way.
    'descent_jaguar',
]
SRC = Path('assets/visuals/descent/foes')
SIZE, FIT = 32, 30


def icon(foe_id: str) -> Image.Image:
    im = Image.open(SRC / f'{foe_id}_south.png').convert('RGBA')
    im = im.crop(im.split()[3].getbbox())
    scale = min(FIT / im.width, FIT / im.height)
    w, h = max(1, round(im.width * scale)), max(1, round(im.height * scale))
    small = im.resize((w, h), Image.Resampling.BOX)
    # A hard edge, as the other icons: a pixel is drawn or clear.
    px = small.load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            px[x, y] = (r, g, b, 255) if a >= 110 else (0, 0, 0, 0)
    out = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    # Centred across, standing on the bottom row but one (as the others).
    out.paste(small, ((SIZE - w) // 2, SIZE - 1 - h), small)
    return out


def main() -> None:
    outdir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('assets/icons/enemies')
    outdir.mkdir(parents=True, exist_ok=True)
    for foe in FOES:
        icon(foe).save(outdir / f'{foe}.png')
        print(outdir / f'{foe}.png')


if __name__ == '__main__':
    main()
