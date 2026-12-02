from pathlib import Path
from PIL import Image,ImageColor
import json,hashlib
from draw import render
p=Path(__file__).parent
for sex in ('male','female'):
 for n in (64,96):
  stem=f'captain_{sex}_{n}'; f=p/(stem+'.png'); im=Image.open(f).convert('RGBA'); data=json.loads((p/(stem+'.json')).read_text()); palette=[ImageColor.getcolor(c,'RGBA') for c in data['palette']]; raw=bytes(c for row in data['pixels'] for i in row for c in palette[i]); assert im.size==(n,n); assert raw==im.tobytes()==render(n,sex).tobytes(); assert set(im.getchannel('A').tobytes())=={0,255}; print(stem,'PASS',len(palette),'colors',hashlib.sha256(f.read_bytes()).hexdigest())
