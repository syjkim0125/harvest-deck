"""Presentation only: approved illustration crops are never fed into sprite renderer."""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import argparse
p=Path(__file__).resolve().parent
ap=argparse.ArgumentParser();ap.add_argument('--reference',required=True,type=Path);a=ap.parse_args()
ref=Image.open(a.reference).convert('RGB');assert ref.size==(1536,1024)
W,H=1220,1110
im=Image.new('RGB',(W,H),'#211e2a');d=ImageDraw.Draw(im)
font=lambda n,b=False:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans'+('-Bold' if b else '')+'.ttf',n)
cream='#FAE1BD';gold='#F8CB8C';muted='#C3ABCA'
d.text((36,24),'VOID CARAVAN  /  CHAR01-V05',font=font(27,True),fill=gold)
d.text((36,62),'SD identity study  |  authored native pixels  |  static 3/4 pose',font=font(18),fill=muted)
for x,label in [(40,'APPROVED SD'),(428,'64 × 64'),(817,'96 × 96')]:d.text((x,111),label,font=font(20,True),fill=cream)
for i,sex in enumerate(('male','female')):
 y=152+i*405;d.text((40,y),sex.upper(),font=font(15,True),fill=gold)
 # original portrait crops, displayed on a cream matte, preserved only as comparison.
 crop=ref.crop((190,0,750,1024) if i==0 else (760,0,1320,1024));crop.thumbnail((260,350),Image.Resampling.LANCZOS)
 d.rectangle((40,y+26,400,y+383),fill='#f4e3d0');im.paste(crop,(40+(360-crop.width)//2,y+26+(357-crop.height)//2))
 for x,n in [(428,64),(817,96)]:
  d.rectangle((x,y+26,x+360,y+383),fill='#3b3441');s=Image.open(p/f'captain_{sex}_{n}.png').convert('RGBA');# equal display size 288? 64*6=384,96*4=384 too tall. 192 both 3x/2x. choose 320 vs 288? 192 both, can do 384 at board heights 400 but 360 area. equal 192 native sprite placed, use 64*5=320 vs 96*3=288 causes diff. equal 192 is smaller; use 384 with taller board. use equal 192 for clean same scale, enlarge 2x board if needed.
  s=s.resize((192,192),Image.Resampling.NEAREST);im.paste(s,(x+84,y+84),s)
  native=Image.open(p/f'captain_{sex}_{n}.png');im.paste(native,(x+(360-n)//2,y+282),native)
  d.text((x+12,y+35),'192 px display • integer scale',font=font(13),fill=muted)
  d.text((x+12,y+260),'Native 1×',font=font(13),fill=muted)
# bottom notes
for x,label in [(40,'Reference illustration'),(428,'Compact pixel clusters'),(817,'More face & material detail')]:d.text((x,987),label,font=font(17),fill=cream)
d.line((40,1021,1177,1021),fill='#956647');d.text((40,1035),'Four transparent PNGs, generated independently on native grids. Reference crops only for visual comparison.',font=font(15),fill=muted);d.text((40,1063),'No automatic pixelation. No animation / runtime adoption. Visual acceptance pending.',font=font(15),fill=muted)
im.save(p/'CHAR-01-SD-native-comparison.png')
