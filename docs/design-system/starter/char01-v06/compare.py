from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import argparse
p=Path(__file__).parent
ap=argparse.ArgumentParser();ap.add_argument('--reference',type=Path,required=True);ap.add_argument('--old',type=Path,required=True);a=ap.parse_args()
f='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'; b='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'; F=lambda s,bold=False:ImageFont.truetype(b if bold else f,s)
im=Image.new('RGB',(1240,1000),'#201D29');d=ImageDraw.Draw(im);gold='#F8CB8C';iv='#FAE1BD';vio='#C3ABCA'
d.text((26,20),'VOID CARAVAN / CHAR01-V06',font=F(28,True),fill=gold);d.text((26,60),'Reference-guided cluster study | independent native grids | same display scale',font=F(16),fill=vio)
ref=Image.open(a.reference).convert('RGB');w,h=ref.size
for row,sex in enumerate(('male','female')):
 y=130+row*415;d.text((26,y-27),sex.upper(),font=F(17,True),fill=gold)
 crop=ref.crop((130 if row==0 else 730,0,730 if row==0 else 1410,h));crop.thumbnail((190,280),Image.Resampling.LANCZOS);im.paste(crop,(26+(200-crop.width)//2,y+(280-crop.height)//2))
 for j,(version,n) in enumerate([('V05',64),('V06',64),('V05',96),('V06',96)]):
  x=245+j*244;d.rounded_rectangle((x,y,x+226,y+380),radius=5,fill='#39333F');d.text((x+9,y+9),f'{version} / {n}px',font=F(17,True),fill=gold if version=='V06' else vio)
  img=Image.open((a.old if version=='V05' else p)/f'captain_{sex}_{n}.png').convert('RGBA');big=img.resize((192,192),Image.Resampling.NEAREST);im.paste(big,(x+17,y+31),big)
  # native sprite on contrasting background (partly off? fit at y+180)
  d.rectangle((x+65,y+243,x+168,y+349),fill='#CDB99D');small=img if n==64 else img.resize((96,96),Image.Resampling.NEAREST);im.paste(small,(x+69+(96-n)//2,y+248),small);d.text((x+10,y+298),'1x',font=F(12),fill=vio)
d.text((26,960),'V06: fewer material accents, connected eye clusters, distinct hair silhouettes. Static study; no runtime acceptance.',font=F(14),fill=vio)
im.save(p/'CHAR01-V06-comparison.png')
