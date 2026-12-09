"""Walk-trial board: renders letter maps with a palette (cells copied 1:1, no resampling of the
sprite itself) next to references at the same pixel scale. usage:
 python3 -I board_walk.py OUT.png SCALE PALETTE.json label=MAP.txt|label=IMAGE.png ...
"""
import json, sys
from PIL import Image, ImageDraw
BG=(236,234,228,255)
def render(path, pal):
    rows=[l.rstrip("\n") for l in open(path) if not l.startswith("#") and l.strip()]
    im=Image.new("RGBA",(len(rows[0]),len(rows)),(0,0,0,0)); px=im.load()
    for y,r in enumerate(rows):
        for x,c in enumerate(r):
            if c!=".": px[x,y]=tuple(pal[c])+(255,)
    return im
out,scale,palp=sys.argv[1],int(sys.argv[2]),sys.argv[3]
pal=json.load(open(palp))
items=[]
for a in sys.argv[4:]:
    lab,p=a.split("=",1)
    im=render(p,pal) if p.endswith(".txt") else Image.open(p).convert("RGBA")
    items.append((lab,im))
H=max(i.height for _,i in items); g=8
W=sum(i.width*scale+g*scale for _,i in items)+g*scale
B=Image.new("RGBA",(W,H*scale+60+H*2+20),BG); d=ImageDraw.Draw(B)
x=g*scale; x1=10
for lab,im in items:
    B.alpha_composite(im.resize((im.width*scale,im.height*scale),Image.NEAREST),(x,10+(H-im.height)*scale))
    d.text((x,H*scale+16),lab,fill=(30,30,40,255))
    B.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x1,H*scale+40+(H-im.height)*2))
    x+=im.width*scale+g*scale; x1+=im.width*2+12
B.convert("RGB").save(out)
