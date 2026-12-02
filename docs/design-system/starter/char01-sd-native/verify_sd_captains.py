"""Verify native PNGs and their exact indexed RGBA pixel grids."""
import hashlib,json
from pathlib import Path
from PIL import Image,ImageColor
from draw_sd_captains import render
ROOT=Path(__file__).resolve().parent
for sex in ('male','female'):
 for n in (64,96):
  stem=f'captain_{sex}_{n}';p=ROOT/(stem+'.png');im=Image.open(p).convert('RGBA');j=json.loads((ROOT/(stem+'.json')).read_text());pal=[ImageColor.getcolor(c,'RGBA') for c in j['palette']];rows=j['pixels']
  assert im.size==(n,n) and (j['width'],j['height'])==(n,n)
  assert len(rows)==n and all(len(r)==n for r in rows)
  assert all(isinstance(v,int) and 0<=v<len(pal) for r in rows for v in r)
  assert bytes(c for r in rows for v in r for c in pal[v])==im.tobytes()==render(n,sex).tobytes()
  assert set(im.getchannel('A').tobytes())=={0,255}
  x0,y0,x1,y1=im.getbbox();assert x0>0 and y0>0 and x1<n and y1<n
  print(f'PASS {stem} palette={len(pal)} bbox={im.getbbox()} sha256={hashlib.sha256(p.read_bytes()).hexdigest()}')
