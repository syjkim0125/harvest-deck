"""VOID CARAVAN CHAR-01: hand-authored native pixels; no source image input.
48-unit construction grid; polygons are rasterized at each target resolution.
Four directions, two idle and four walk poses, separate compositing layers.
Research prototype, not a production Godot asset or a final customization rig.
"""
from pathlib import Path
import argparse, json
from PIL import Image, ImageDraw

P = dict(ink='#271F26', dark='#3D2B2A', hair='#543429', hairmid='#805038', hairlight='#BE8050', skinshade='#B96C50', skin='#E2A06E', skinlight='#FFD29A', ivory='#F2D6A8', cloth='#D2B58F', clothshade='#94765F', rustdark='#703630', rust='#AC4D34', rustlight='#D77B49', pantsdark='#35313A', pants='#54454A', pantlight='#77605A', leatherdark='#4F352E', leather='#91613C', leatherlight='#BF8A50', brass='#E7AF64', lens='#565069', lenslight='#ABC2C6', eye='#39282A')
LAYERS=('legs','body','head','hair','gear','scarf')
DIRECTIONS=('front','right','back','left')
FRAMES=('idle0','idle1','walk0','walk1','walk2','walk3')

class Canvas:
    def __init__(self,n):
        self.n=n; self.im=Image.new('RGBA',(n,n)); self.d=ImageDraw.Draw(self.im)
    def xy(self,p): return tuple(max(0,min(self.n-1,round(v*(self.n-1)/47))) for v in p)
    def poly(self,pts,c,outline=None): self.d.polygon([self.xy(p) for p in pts],fill=P[c],outline=P[outline] if outline else None)
    def line(self,pts,c,w=1): self.d.line([self.xy(p) for p in pts], fill=P[c],width=max(1,round(w*self.n/48)))
    def box(self,a,b,c): self.d.rectangle([self.xy(a),self.xy(b)],fill=P[c])
    def dot(self,x,y,c): self.d.point(self.xy((x,y)),fill=P[c])

def render(n, direction='front', frame='idle0', return_layers=False):
    if n not in (32,48): raise ValueError(n)
    if direction=='left':
        im,ls=render(n,'right',frame,True)
        ls={k:v.transpose(Image.Transpose.FLIP_LEFT_RIGHT) for k,v in ls.items()}
        return (im.transpose(Image.Transpose.FLIP_LEFT_RIGHT),ls) if return_layers else im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    if direction not in DIRECTIONS or frame not in FRAMES: raise ValueError((direction,frame))
    side=direction=='right'; back=direction=='back'; detail=n>=48
    # Two idle poses and four explicit gait poses. Foot baseline is stable;
    # lifted foot is deliberate. Upper body has one-pixel vertical bob.
    stride={'idle0':0,'idle1':0,'walk0':-2,'walk1':0,'walk2':2,'walk3':0}[frame]
    bob={'idle0':0,'idle1':1,'walk0':0,'walk1':1,'walk2':0,'walk3':1}[frame]
    C={k:Canvas(n) for k in LAYERS}
    def poly(layer,pts,c,o=None,dx=0,dy=0): C[layer].poly([(x+dx,y+dy) for x,y in pts],c,o)
    def box(layer,a,b,c,dx=0,dy=0): C[layer].box((a[0]+dx,a[1]+dy),(b[0]+dx,b[1]+dy),c)
    def line(layer,pts,c,w=1,dx=0,dy=0): C[layer].line([(x+dx,y+dy) for x,y in pts],c,w)
    def dot(layer,x,y,c,dy=0): C[layer].dot(x,y+dy,c)
    # boots and cargo trousers: silhouettes defined separately for side/front/back.
    if side:
        for off,lift,shade in [(-stride, 2 if frame=='walk1' else 1 if frame=='walk0' else 0, 'pantsdark'),(stride,2 if frame=='walk3' else 1 if frame=='walk2' else 0,'pants')]:
            poly('legs',[(18,29),(29,29),(29+off,35),(26+off,39-lift),(29+off,40-lift),(31+off,44-lift),(20+off,44-lift),(19+off,40-lift),(19+off,36)],shade,'ink')
            poly('legs',[(20+off,38-lift),(27+off,38-lift),(28+off,41-lift),(31+off,42-lift),(31+off,43-lift),(20+off,43-lift)],'leatherdark')
            line('legs',[(21+off,39-lift),(27+off,39-lift)],'leatherlight')
        poly('legs',[(21,30),(28,31),(26+stride,36),(23+stride,37),(21+stride,35)],'pantlight')
        if detail: box('legs',(24+stride,33),(28+stride,36),'leatherdark'); line('legs',[(24+stride,33),(28+stride,33)],'leatherlight')
    else:
        for x,off,lift in [(16,stride,2 if frame=='walk3' else 1 if frame=='walk2' else 0),(25,-stride,2 if frame=='walk1' else 1 if frame=='walk0' else 0)]:
            poly('legs',[(x,29),(x+8,29),(x+8+off,35),(x+7+off,39-lift),(x+9+off,42-lift),(x+9+off,44-lift),(x-1+off,44-lift),(x-1+off,41-lift),(x+off,36)],'pants','ink')
            poly('legs',[(x+1,30),(x+4,30),(x+4+off,36),(x+2+off,38-lift),(x+1+off,36)],'pantlight')
            poly('legs',[(x+off,38-lift),(x+7+off,38-lift),(x+7+off,41-lift),(x+9+off,42-lift),(x+8+off,43-lift),(x+off,43-lift)],'leatherdark')
            line('legs',[(x+1+off,39-lift),(x+6+off,39-lift)],'leatherlight')
            if detail: line('legs',[(x+2+off,41-lift),(x+5+off,41-lift)],'brass'); dot('legs',x+7+off,42-lift,'leather')
        if detail:
            box('legs',(16,32),(19,36),'leatherdark');line('legs',[(16,32),(19,32)],'leatherlight')
            box('legs',(29,32),(32,36),'leatherdark');line('legs',[(29,32),(32,32)],'leatherlight')
    # torso & sleeve shapes, separate from body colors / equipment.
    if side:
        poly('body',[(18,17),(27,17),(30,21),(30,29),(28,32),(18,31),(15,26),(16,21)],'cloth','ink',dy=bob)
        poly('body',[(22,19),(28,20),(29,26),(27,28),(21,26)],'ivory',dy=bob)
        arm= -stride if stride else 0
        poly('body',[(21,21),(27,21),(29+arm,26),(26+arm,30),(23+arm,30),(20+arm,26)],'cloth','ink',dy=bob)
        line('body',[(22,22),(25,23),(26+arm,25)],'ivory',dy=bob)
        poly('body',[(23+arm,27),(27+arm,27),(27+arm,31),(25+arm,33),(22+arm,31)],'skin','ink',dy=bob)
        box('body',(22+arm,30),(26+arm,32),'leatherdark',dy=bob)
    else:
        poly('body',[(18,17),(29,17),(33,20),(33,28),(30,32),(17,32),(14,28),(14,21)],'cloth','ink',dy=bob)
        poly('body',[(18,20),(23,21),(23,29),(18,29),(16,26)],'ivory',dy=bob)
        poly('body',[(25,21),(29,20),(31,25),(29,29),(25,29)],'ivory',dy=bob)
        for x,off in [(12,stride),(30,-stride)]:
            poly('body',[(x+2,20),(x+6,21),(x+5+off,26),(x+3+off,28),(x+off,27),(x+off,24)],'cloth','ink',dy=bob)
            line('body',[(x+1+off,25),(x+4+off,26)],'ivory',dy=bob)
            poly('body',[(x+1+off,27),(x+4+off,27),(x+4+off,31),(x+2+off,33),(x+off,31)],'skin','ink',dy=bob)
            box('body',(x+off,30),(x+3+off,31),'leatherdark',dy=bob)
        if not back: line('body',[(24,22),(24,29)],'clothshade',dy=bob)
    # head: warm face, clear features; back has no face details.
    if side:
        poly('head',[(17,7),(25,5),(30,8),(32,12),(33,14),(31,16),(30,19),(26,20),(25,22),(20,21),(19,18),(15,15),(15,10)],'skin','ink',dy=bob)
        poly('head',[(23,9),(28,9),(30,12),(30,16),(27,18),(23,17)],'skinlight',dy=bob)
        box('head',(27,12),(29,14),'eye',dy=bob); dot('head',29,12,'ivory',bob)
        line('head',[(27,17),(30,16)],'skinshade',dy=bob)
        if detail: dot('head',26,16,'skinshade',bob)
        poly('head',[(17,13),(20,12),(21,14),(19,16),(17,15)],'skinshade',dy=bob)
    elif not back:
        poly('head',[(16,7),(22,5),(29,6),(33,10),(33,15),(30,19),(26,21),(21,21),(17,18),(14,16),(14,10)],'skin','ink',dy=bob)
        poly('head',[(18,10),(29,9),(31,12),(30,17),(27,19),(22,20),(18,17)],'skinlight',dy=bob)
        # Eye marks remain discrete at 32px. Idle1 is a tiny breath, not a blink.
        box('head',(19,13),(20,14),'eye',dy=bob);box('head',(27,13),(28,14),'eye',dy=bob)
        if detail:
            dot('head',20,13,'ivory',bob);dot('head',28,13,'ivory',bob)
            dot('head',17,16,'skinshade',bob);dot('head',29,16,'skinshade',bob)
        dot('head',24,16,'skinshade',bob); line('head',[(23,18),(25,18),(27,17)],'skinshade',dy=bob)
    else:
        poly('head',[(16,8),(30,7),(33,13),(30,19),(26,21),(20,20),(15,16)],'skinshade','ink',dy=bob)
    # Deliberate hair clusters, with a tousled silhouette and warm highlights.
    if side:
        poly('hair',[(13,11),(11,9),(14,7),(13,5),(18,5),(19,2),(23,4),(27,3),(31,6),(34,9),(31,12),(28,9),(25,10),(23,14),(21,12),(20,16),(17,17),(14,15)],'hair','ink',dy=bob)
        poly('hair',[(14,8),(19,5),(25,5),(29,7),(23,8),(19,12),(15,12)],'hairmid',dy=bob)
        line('hair',[(15,7),(20,6),(24,5)],'hairlight',dy=bob)
        if detail: line('hair',[(14,10),(18,9),(21,7)],'hairmid',dy=bob)
    elif back:
        poly('hair',[(13,11),(11,8),(15,6),(14,4),(20,5),(23,2),(26,4),(30,3),(33,7),(35,9),(33,12),(34,15),(30,17),(27,20),(23,18),(20,20),(16,17),(13,15)],'hair','ink',dy=bob)
        poly('hair',[(15,8),(20,5),(25,5),(29,7),(26,10),(22,13),(20,16),(17,13)],'hairmid',dy=bob)
        poly('hair',[(26,7),(31,8),(31,13),(28,17),(25,16),(27,12)],'dark',dy=bob)
        line('hair',[(15,8),(20,6),(23,5)],'hairlight',dy=bob)
        if detail: line('hair',[(20,9),(24,7),(27,6)],'hairlight',dy=bob)
    else:
        poly('hair',[(13,13),(11,10),(14,8),(12,6),(17,6),(17,3),(21,5),(24,2),(27,4),(31,4),(35,8),(33,11),(34,14),(30,12),(29,9),(26,10),(23,13),(22,10),(18,13),(17,17),(14,16)],'hair','ink',dy=bob)
        poly('hair',[(14,8),(19,5),(24,5),(29,6),(25,8),(21,10),(18,12),(15,11)],'hairmid',dy=bob)
        line('hair',[(15,7),(19,6),(22,5)],'hairlight',dy=bob)
        if detail: line('hair',[(15,10),(20,8),(24,7)],'hairlight',dy=bob)
    # gear layer: leather straps, buckle and distinctive brass aviator goggles.
    if back:
        line('gear',[(18,21),(28,29)],'leatherdark',2,dy=bob);line('gear',[(29,21),(19,29)],'leatherdark',2,dy=bob)
        poly('gear',[(20,23),(27,23),(29,26),(28,30),(19,30),(18,27)],'leather','ink',dy=bob)
        line('gear',[(20,24),(27,24)],'leatherlight',dy=bob)
        line('gear',[(15,9),(29,8),(33,10)],'leatherdark',2,dy=bob)
    elif side:
        line('gear',[(19,21),(20,29)],'leatherdark',2,dy=bob)
        box('gear',(15,27),(18,32),'leatherdark',dy=bob);line('gear',[(15,27),(18,27)],'leatherlight',dy=bob)
        line('gear',[(16,8),(28,6)],'leatherdark',2,dy=bob)
        poly('gear',[(25,5),(30,5),(32,7),(31,10),(26,10),(24,8)],'brass','ink',dy=bob)
        box('gear',(26,6),(29,8),'lens',dy=bob);dot('gear',27,6,'lenslight',bob)
    else:
        for x in (18,28):
            line('gear',[(x,21),(x,29)],'leatherdark',2,dy=bob)
            if detail: dot('gear',x,24,'brass',bob)
        box('gear',(15,29),(19,33),'leatherdark',dy=bob);line('gear',[(16,29),(18,29)],'leatherlight',dy=bob)
        line('gear',[(15,8),(31,6)],'leatherdark',2,dy=bob)
        for x,y in [(18,5),(26,5)]:
            poly('gear',[(x,y),(x+5,y),(x+6,y+2),(x+5,y+4),(x,y+4),(x-1,y+2)],'brass','ink',dy=bob)
            box('gear',(x+1,y+1),(x+4,y+2),'lens',dy=bob)
            if detail: dot('gear',x+1,y+1,'lenslight',bob)
    line('gear',[(18,30),(29,30)],'leatherdark',2,dy=bob)
    if not back:
        box('gear',(23,29),(26,31),'brass',dy=bob);dot('gear',24,30,'dark',bob)
    # scarf on top of straps; asymmetrical short tail keeps silhouette readable.
    if side:
        poly('scarf',[(18,17),(25,19),(31,17),(31,21),(27,23),(20,22),(15,21),(13,24),(12,23),(14,18)],'rust','ink',dy=bob)
        line('scarf',[(15,19),(20,20),(26,21),(30,19)],'rustlight',dy=bob)
    elif back:
        poly('scarf',[(16,17),(23,19),(31,17),(32,20),(27,23),(27,28),(24,29),(22,23),(16,21)],'rust','ink',dy=bob)
        line('scarf',[(17,19),(23,21),(29,19)],'rustlight',dy=bob)
    else:
        poly('scarf',[(15,17),(22,19),(28,18),(32,17),(33,20),(29,23),(24,25),(19,23),(15,21)],'rust','ink',dy=bob)
        poly('scarf',[(17,19),(23,21),(30,19),(27,22),(24,23),(20,21)],'rustlight',dy=bob)
        if detail: line('scarf',[(18,22),(23,24),(29,21)],'rustdark',dy=bob)
    layers={k:v.im for k,v in C.items()}; im=Image.new('RGBA',(n,n))
    for layer in LAYERS: im.alpha_composite(layers[layer])
    return (im,layers) if return_layers else im

def produce(out):
    out.mkdir(parents=True,exist_ok=True)
    for n in (32,48):
        sheet=Image.new('RGBA',(n*len(FRAMES),n*len(DIRECTIONS)))
        layer_sheets={k:Image.new('RGBA',sheet.size) for k in LAYERS}
        for y,d in enumerate(DIRECTIONS):
            for x,f in enumerate(FRAMES):
                im,ls=render(n,d,f,True);sheet.paste(im,(x*n,y*n))
                for k,v in ls.items():layer_sheets[k].paste(v,(x*n,y*n))
        sheet.save(out/f'captain_male_{n}_sheet.png')
        render(n).save(out/f'captain_male_{n}_front.png')
        for k,v in layer_sheets.items():v.save(out/f'captain_male_{n}_layer_{k}.png')
        palette=[];idx={}; rows=[]
        for y in range(sheet.height):
            row=[]
            for x in range(sheet.width):
                px=sheet.getpixel((x,y));key='#'+''.join(f'{c:02X}' for c in px)
                if key not in idx: idx[key]=len(palette);palette.append(key)
                row.append(idx[key])
            rows.append(row)
        (out/f'captain_male_{n}_sheet.json').write_text(json.dumps(dict(width=sheet.width,height=sheet.height,cell=[n,n],pivot=[n//2,round(44*(n-1)/47)],directions=DIRECTIONS,frames=FRAMES,palette=palette,pixels=rows),separators=(',',':'))+'\n')
    # Native sheets are the assets. The display board is nearest-neighbor only.
    from PIL import ImageFont
    board=Image.new('RGB',(1040,700),'#1C1D2A');d=ImageDraw.Draw(board)
    font='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'; bold='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
    F=lambda size:ImageFont.truetype(font,size);B=lambda size:ImageFont.truetype(bold,size)
    d.text((32,22),'VOID CARAVAN  /  CHAR-01',font=B(22),fill='#F8CB8C');d.text((32,57),'Native pixel study · male captain',font=F(18),fill='#FAE1BD')
    d.line((32,92,1008,92),fill='#956647',width=2)
    for i,n in enumerate((32,48)):
        y=115+i*255;d.text((35,y),f'{n} × {n}',font=B(22),fill='#FAE1BD');d.text((35,y+30),'front / side / back',font=F(13),fill='#C3ABCA')
        for j,dir in enumerate(('front','right','back')):
            im=render(n,dir);factor=6 if n==32 else 4; im=im.resize((n*factor,n*factor),Image.Resampling.NEAREST)
            x=195+j*260;d.rounded_rectangle((x-8,y-7,x+200,y+201),radius=4,fill='#252330',outline='#51404B');board.paste(im,(x,y),im);d.text((x,y+207),dir.upper(),font=F(13),fill='#C3ABCA')
    d.text((34,645),'Authored native grid · transparent PNGs · 4 directions / 6 poses · nearest preview',font=F(15),fill='#F8CB8C')
    d.text((34,669),'Prototype: not a final rig, walk cycle or Godot runtime approval.',font=F(13),fill='#C3ABCA')
    board.save(out/'captain_male_comparison.png')
    # Preview of the four explicit walk poses, with flat background for GIF compatibility.
    frames=[]
    for f in FRAMES[2:]:
        strip=Image.new('RGB',(720,240),'#252330')
        for j,di in enumerate(('front','right','back')):
            s=render(48,di,f).resize((192,192),Image.Resampling.NEAREST);strip.paste(s,(24+j*240,20),s)
        frames.append(strip)
    frames[0].save(out/'captain_male_walk_preview.gif',save_all=True,append_images=frames[1:],duration=150,loop=0,disposal=2)
if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--out',type=Path,default=Path(__file__).resolve().parent);produce(ap.parse_args().out)
