"""Verify the archived PNG, layer sheets, and indexed data against renderer."""
from pathlib import Path
import json, hashlib
from PIL import Image, ImageColor
from draw_captain import render, LAYERS, DIRECTIONS, FRAMES
ROOT=Path(__file__).resolve().parent
for n in (32,48):
    png=ROOT/f'captain_male_{n}_sheet.png'
    sheet=Image.open(png).convert('RGBA'); assert sheet.size==(n*6,n*4)
    data=json.loads((ROOT/f'captain_male_{n}_sheet.json').read_text()); assert (data['width'],data['height'])==sheet.size
    pal=[ImageColor.getcolor(c,'RGBA') for c in data['palette']]
    assert len(data['pixels'])==sheet.height and all(len(row)==sheet.width for row in data['pixels'])
    assert bytes(c for row in data['pixels'] for i in row for c in pal[i])==sheet.tobytes()
    layers=[Image.open(ROOT/f'captain_male_{n}_layer_{k}.png').convert('RGBA') for k in LAYERS]
    merged=Image.new('RGBA',sheet.size)
    for a in layers: merged.alpha_composite(a)
    assert merged.tobytes()==sheet.tobytes()
    assert set(sheet.getchannel('A').tobytes())=={0,255}
    assert Image.open(ROOT/f'captain_male_{n}_front.png').convert('RGBA').tobytes()==render(n).tobytes()
    for y,d in enumerate(DIRECTIONS):
        walk=[]
        for x,f in enumerate(FRAMES):
            a=sheet.crop((x*n,y*n,(x+1)*n,(y+1)*n)); assert a.tobytes()==render(n,d,f).tobytes()
            if x>=2: walk.append(a.tobytes())
        assert len(set(walk))==4,(n,d,'duplicate walk frame')
    print(f'PASS {n}px · 24 cells · 4 distinct walk poses per direction · 6 layers · JSON RGBA identical · {hashlib.sha256(png.read_bytes()).hexdigest()}')
