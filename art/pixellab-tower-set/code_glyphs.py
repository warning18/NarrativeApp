"""Five diagram glyphs drawn in code at 24 px (Apollo colours): timer, history, leave, warning; the dice fallback reuses the bookmark die. python3 art/pixellab-tower-set/code_glyphs.py"""
import math,os
from PIL import Image,ImageDraw
INK=(9,10,20,255);PAPER=(235,237,233,255);RED=(165,48,48,255);ORANGE=(222,158,65,255);BROWN=(122,72,65,255);TEAL=(79,143,186,255);GREY=(87,114,119,255)
OUT='art/pixellab-tower-set/final/';os.makedirs(OUT,exist_ok=True)
def new():return Image.new('RGBA',(24,24),(0,0,0,0))
def timer():
    im=new();d=ImageDraw.Draw(im);d.ellipse((3,5,20,22),fill=PAPER,outline=INK);d.rectangle((10,2,13,4),fill=INK);d.rectangle((7,2,16,3),fill=INK)
    d.line((11,13,11,8),fill=INK);d.line((11,13,16,15),fill=RED);d.point((11,13),fill=INK);d.line((17,6,19,4),fill=INK);return im
def history():
    im=new();d=ImageDraw.Draw(im);d.arc((3,3,20,20),40,330,fill=TEAL,width=2);d.polygon([(2,5),(2,12),(8,9)],fill=TEAL,outline=INK)
    d.line((11,7,11,12),fill=INK);d.line((11,12,15,14),fill=INK);d.arc((3,3,20,20),40,330,fill=INK,width=1);return im
def leave():
    im=new();d=ImageDraw.Draw(im);d.rectangle((3,2,13,21),fill=BROWN,outline=INK);d.rectangle((5,4,11,19),fill=(60,34,40,255));d.point((10,12),fill=ORANGE)
    d.line((12,12,21,12),fill=RED,width=2);d.polygon([(22,12),(17,8),(17,16)],fill=RED,outline=INK);return im
def warning():
    im=new();d=ImageDraw.Draw(im);d.polygon([(11.5,2),(22,21),(1,21)],fill=ORANGE,outline=INK);d.rectangle((11,8,12,14),fill=INK);d.rectangle((11,17,12,18),fill=INK);return im
for n,f in (('timer',timer),('history',history),('leave',leave),('warning',warning)):f().save(f'{OUT}{n}24.png')
Image.open('art/pixellab-bookmarks/handoff/die_24.png').save(f'{OUT}dice_fallback24.png')
print(os.listdir(OUT))
