from pathlib import Path
from PIL import Image
import json, hashlib
P = Path(__file__).resolve().parent
W,H=64,96
rows=[['.']*W for _ in range(H)]
for ln in (P/'silhouette.spans').read_text().splitlines():
    if not ln or ln.startswith('#'): continue
    y,s=ln.split(':'); y=int(y)
    for span in s.split():
        a,b=map(int,span.split('-')); assert 0<=a<=b<W and 0<=y<H
        for x in range(a,b+1): rows[y][x]='#'
rows=[''.join(row) for row in rows]
img=Image.new('RGBA',(W,H)); img.putdata([(0,0,0,255) if c=='#' else (0,0,0,0) for row in rows for c in row])
img.save(P/'silhouette.png')
(P/'pixel-map.json').write_text(json.dumps({'canvas':[W,H],'palette':{'.':[0,0,0,0],'#':[0,0,0,255]},'rows':rows,'status':'GATE_A_CANDIDATE'},indent=2)+'\n')
# Exact pixel comparison, 4-connected components; these are technical metrics only.
assert Image.open(P/'silhouette.png').convert('RGBA').tobytes()==img.tobytes()
pts={(x,y) for y,row in enumerate(rows) for x,c in enumerate(row) if c=='#'}
remaining=set(pts); components=[]
while remaining:
    q=[remaining.pop()]; n=0
    while q:
        x,y=q.pop(); n+=1
        for v in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
            if v in remaining: remaining.remove(v); q.append(v)
    components.append(n)
print({'bbox':img.getbbox(),'opaque_pixels':len(pts),'components':sorted(components,reverse=True),'alpha':sorted(set(img.getchannel('A').getdata()))})
assert len(components)==1
