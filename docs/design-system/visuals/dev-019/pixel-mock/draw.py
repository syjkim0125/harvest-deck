# Native pixel mocks drawn by code (PIXEL-ART-01 style): 240x427 native, x2 nearest.
from PIL import Image, ImageDraw, ImageFont
import random
import os
# Galmuri (OFL 1.1) TTF folder: npm pack galmuri@2.40.3 -> package/dist/
F=os.environ.get('GALMURI_DIR','./galmuri/dist/').rstrip('/')+'/'
f11=ImageFont.truetype(F+'Galmuri11.ttf',12); f11b=ImageFont.truetype(F+'Galmuri11-Bold.ttf',12)
f9=ImageFont.truetype(F+'Galmuri9.ttf',10); f14=ImageFont.truetype(F+'Galmuri14.ttf',15); f7=ImageFont.truetype(F+'Galmuri7.ttf',8)
W,H=240,427
C=dict(wall0='#1f2328',wall1='#2c3438',wall2='#3d4a4c',wall3='#56676a',seam='#171a1e',pipe0='#4a3a52',pipe1='#6e5878',pipe2='#9a82a0',
 panel='#25272d',pline='#5a5f66',plite='#7d838a',title='#31343b',ink='#d7dcdc',mute='#8d9496',
 amber='#f2b45a',amberd='#7a4a22',amberbg='#2e1d12',rust='#b5562f',rustl='#d9773d',teal='#5fb8a8',tealb='#8fe3cf',teald='#2f5c56',
 paper='#e6dfcf',paper2='#cfc6b0',pink='#2a2622',red='#a8322c',redl='#c94a3e',green='#6be36b',sky0='#0b0f1e',sky1='#1c1838',
 navy='#23202e',navy2='#2d2a3b')
def img():
    im=Image.new('RGB',(W,H),C['wall0']); d=ImageDraw.Draw(im); d.fontmode='1'; return im,d
def T(d,xy,s,f=f11,c='ink',anchor='la'): d.text(xy,s,font=f,fill=C.get(c,c),anchor=anchor)
def wrap(s,f,w):
    out,line=[], ''
    for ch in s:
        if f.getlength(line+ch)>w and line: 
            # break at last space if possible
            if ' ' in line: i=line.rfind(' '); out.append(line[:i]); line=line[i+1:]+ch
            else: out.append(line); line=ch
        else: line+=ch
    out.append(line); return out
def wall(d,dim=False):
    d.rectangle([0,0,W,H],fill=C['wall1'])
    for x in range(0,W,40):
        d.rectangle([x,0,x+38,H],fill=C['wall1']); d.line([x+39,0,x+39,H],fill=C['seam']); d.line([x,0,x,H],fill=C['wall2'])
        for y in range(10,H,60): d.point([(x+4,y),(x+34,y)],fill=C['wall3'])
    d.rectangle([0,6,W,11],fill=C['pipe1']); d.line([0,6,W,6],fill=C['pipe2']); d.line([0,11,W,11],fill=C['pipe0'])
    for x in range(18,W,52): d.rectangle([x,4,x+4,13],fill=C['pipe0']); d.line([x,4,x+4,4],fill=C['pipe2'])
    random.seed(3)
    for _ in range(120):
        x,y=random.randrange(W),random.randrange(H); d.point((x,y),fill=C['wall0'])
def frame(d,x,y,w,h,fill='panel',line='pline',lite='plite'):
    d.rectangle([x,y,x+w-1,y+h-1],fill=C[fill],outline=C[line]); d.line([x+1,y+1,x+w-2,y+1],fill=C[lite])
def window(d,x,y,w,h,title):
    frame(d,x,y,w,h); d.rectangle([x+1,y+1,x+w-2,y+13],fill=C['title']); d.line([x+1,y+14,x+w-2,y+14],fill=C['pline'])
    T(d,(x+w//2,y+8),title,f9,'ink','mm'); bx=x+w-12
    d.rectangle([bx,y+3,bx+8,y+11],outline=C['plite']); d.line([bx+2,y+5,bx+6,y+9],fill=C['ink']); d.line([bx+6,y+5,bx+2,y+9],fill=C['ink'])
ICON={
 'piloting':["....####....","..##....##..",".#...##...#.",".#..####..#.","#..##..##..#","####.##.####","#...#..#...#",".#..#..#..#.",".#...##...#.","..##....##..","....####....","............"],
 'survey':["............","...#####....","..#.....#...",".#..##...#..",".#.#.....#..",".#.......#..",".#.......#..","..#.....#...","...######...","........##..",".........##.","..........##"],
 'combat':["#.........#.",".#.......#..","..#.....#...","...#...#....","....#.#.....",".....#......","....#.#.....","...#...#....",".##.....##..","##.......##.","#.........#.","............"],
 'engineering':["........##..",".......#..#.","......#..#..",".....#..#...","....#..#....","...#..#.....","..#..#......",".#..#.......","#..#........","#.#.........",".#..........","............"],
 'medicine':["....####....","....#..#....","....#..#....","#####..#####","#..........#","#..........#","#####..#####","....#..#....","....#..#....","....####....","............","............"],
 'negotiation':["............",".#########..","#.........#.","#..#.#.#..#.","#.........#.",".####..###..","....#.#.....","....##......","............","............","............","............"],
}
def icon(d,x,y,k,c='tealb'):
    for j,row in enumerate(ICON[k]):
        for i,ch in enumerate(row):
            if ch=='#': d.point((x+i,y+j),fill=C[c])
def scene(d,x,y,w,h):
    for j in range(h):
        t=j/h; r=int(11+(28-11)*t); g=int(15+(24-15)*t); b=int(30+(56-30)*t); d.line([x,y+j,x+w-1,y+j],fill=(r,g,b))
    random.seed(9)
    for _ in range(40): d.point((x+random.randrange(w),y+random.randrange(h)),fill='#c9d4ff' if random.random()<.7 else '#ffffff')
    # planet edge
    for j in range(h):
        for i in range(w):
            dx,dy=i-w*1.05,j-h*1.25
            if dx*dx/(w*0.55)**2+dy*dy/(h*0.75)**2<1: d.point((x+i,y+j),fill=C['navy2'] if dx*dx/(w*0.55)**2+dy*dy/(h*0.75)**2>0.93 else '#4a3a6e')
    # asteroids
    for ax,ay,r in [(20,60,5),(46,72,3),(150,18,4),(170,30,2)]:
        d.ellipse([x+ax-r,y+ay-r,x+ax+r,y+ay+r],fill='#5b5560'); d.point((x+ax-r//2,y+ay-r//2),fill='#8a8290')
    # derelict ship
    sx,sy=x+70,y+38
    pts=[(0,10),(40,4),(58,10),(40,16)]; d.polygon([(sx+a,sy+b) for a,b in pts],fill='#6f7688',outline='#2a2e3a')
    d.line([sx+6,sy+9,sx+40,sy+5],fill='#a3aabb'); d.rectangle([sx+14,sy+8,sx+26,sy+12],fill='#2a2e3a')
    d.polygon([(sx+36,sy+5),(sx+42,sy-4),(sx+46,sy+6)],fill='#535a6c'); d.polygon([(sx+34,sy+15),(sx+42,sy+24),(sx+45,sy+13)],fill='#484e5f')
    bx,by=sx+58,sy+10
    for rr,cc in [(6,'#5a1f2a'),(4,'#9c2f34'),(2,'#ff6a5a')]: d.ellipse([bx-rr,by-rr,bx+rr,by+rr],fill=cc)
    d.point((bx,by),fill='#ffe1d9')
def mock_question():
    im,d=img(); wall(d)
    # LED sign
    d.rectangle([8,16,96,42],fill=C['amberbg'],outline=C['amberd']); T(d,(52,23),'선장 등록',f9,'amber','mm'); T(d,(52,35),'질문 1 / 5',f7,'rustl','mm')
    d.rectangle([180,20,232,38],fill='#0d1a18',outline=C['teald']); T(d,(206,29),'SIGNAL',f7,'green','mm')
    # monitor
    d.rectangle([10,48,229,170],fill='#3b4146'); d.rectangle([12,50,227,168],fill='#2a2f34'); d.line([12,50,227,50],fill='#5d666b')
    for p in [(15,53),(224,53),(15,165),(224,165)]: d.point(p,fill='#8a9296')
    scene(d,17,55,206,96); d.rectangle([17,152,222,165],fill='#141719'); T(d,(21,159),'수신: 구조 신호 · 소행성대 심층',f7,'tealb','lm')
    # dialogue window
    window(d,8,178,224,62,'조난 신호')
    for i,l in enumerate(wrap('소행성대 깊은 곳에서 구조 신호가 깜빡인다. 연료는 왕복 한 번 분량.',f11,210)): T(d,(15,197+i*15),l)
    opts=[('piloting','바로 들어간다','조종'),('survey','드론부터 띄운다','탐색'),('medicine','의료 키트를 챙긴다','의술'),('negotiation','통신부터 건다','교섭')]
    y=248
    for k,(ic,txt,tag) in enumerate(opts):
        sel=k==1
        d.rectangle([8,y,231,y+30],fill=C['amberbg'] if sel else C['panel'],outline=C['amber'] if sel else C['pline'])
        d.rectangle([12,y+5,31,y+24],fill='#16181c',outline=C['plite']); icon(d,16,y+9,ic,'amber' if sel else 'tealb')
        T(d,(38,y+15),txt,f11,'ink','lm'); tw=f9.getlength(tag+' +')
        d.rectangle([224-tw-6,y+9,226,y+21],fill=C['teald']); T(d,(225-tw-3,y+15),tag+' +',f9,'tealb','lm')
        y+=35
    d.rectangle([8,392,231,418],fill='#16181c',outline=C['teald']); T(d,(120,405),'한 번 더 누르면 확정',f9,'mute','mm')
    return im
def mock_record():
    im,d=img(); wall(d)
    x,y,w,h=12,20,216,368
    d.rectangle([x+3,y+3,x+w+2,y+h+2],fill='#121417')
    d.rectangle([x,y,x+w-1,y+h-1],fill=C['paper'],outline=C['paper2'])
    for yy in range(y+8,y+h-4,14): d.rectangle([x-3,yy,x+2,yy+3],fill='#8a8f94')
    d.rectangle([x+8,y+8,x+w-9,y+22],fill=C['red']); T(d,(x+w//2,y+15),'선장 등록부',f11b,'paper','mm')
    # badge
    d.polygon([(x+w-30,y+4),(x+w-16,y+4),(x+w-16,y+20),(x+w-23,y+26),(x+w-30,y+20)],fill=C['redl'],outline='#6b1e1a'); d.point((x+w-23,y+13),fill=C['paper'])
    # portrait slot
    px,py=x+10,y+30; d.rectangle([px,py,px+57,py+69],fill=C['paper2'],outline='#9c927c')
    for i in range(0,58+70,6): d.line([px+max(0,i-69),py+min(69,i),px+min(57,i),py+max(0,i-57)],fill='#d9d0bb')
    T(d,(px+29,py+35),'초상',f9,'#7d7462','mm')
    rows=[('성명','이름 없음'),('주 직업','교섭가'),('보조','수색대원'),('출신','전쟁 피난민')]
    ry=py
    for lab,val in rows:
        d.rectangle([px+62,ry,px+105,ry+15],fill=C['redl']); T(d,(px+66,ry+8),lab,f9,'paper','lm')
        d.rectangle([px+105,ry,x+w-11,ry+15],outline='#b8ae96'); T(d,(px+110,ry+8),val,f11,'pink','lm'); ry+=18
    # skills
    sy=y+108; d.rectangle([x+8,sy,x+w-9,sy+12],fill=C['red']); T(d,(x+12,sy+6),'숙련',f9,'paper','lm')
    sk=[('조종',10),('탐색',30),('전투',10),('공학',10),('의술',10),('교섭',45),('교감',10)]
    yy=sy+17
    for n,v in sk:
        T(d,(x+12,yy+5),n,f9,'pink','lm'); bx=x+42
        for s in range(20):
            on=s<round(v/50*20); d.rectangle([bx+s*7,yy+1,bx+s*7+5,yy+8],fill=(C['red'] if on else '#d6ceba'))
        T(d,(x+w-12,yy+5),str(v),f9,'pink','rm'); yy+=13
    # factions
    fy=yy+5; d.rectangle([x+8,fy,x+w-9,fy+12],fill=C['red']); T(d,(x+12,fy+6),'세력 관계',f9,'paper','lm')
    fac=[('Vela',0),('Outriders',0),('Helion',-2),('Ashline',2),('Choir',0),('Corsairs',0)]
    lab={-2:'적대',-1:'경계',0:'중립',1:'호의',2:'우호'}
    yy=fy+17
    for n,v in fac:
        T(d,(x+12,yy+5),n,f9,'pink','lm'); bx=x+82
        for s in range(5):
            lv=s-2; on=(lv==v); col=(C['redl'] if v<0 else ('#4f8a6e' if v>0 else '#7d7462')) if on else '#d6ceba'
            d.rectangle([bx+s*17,yy,bx+s*17+14,yy+9],fill=col,outline='#b8ae96')
        T(d,(x+w-12,yy+5),lab[v],f9,'pink','rm'); yy+=13
    # stamp
    sx,sy2=x+w-62,y+h-34; d.rectangle([sx,sy2,sx+48,sy2+22],outline=C['redl']); d.rectangle([sx+2,sy2+2,sx+46,sy2+20],outline=C['redl']); T(d,(sx+24,sy2+11),'심사 대기',f9,'redl','mm')
    T(d,(x+12,y+h-18),'서명: ________',f9,'#7d7462','lm')
    # button
    d.polygon([(20,398),(220,398),(228,406),(228,418),(12,418),(12,406)],fill=C['teald'],outline=C['tealb']); T(d,(120,408),'서명하고 함선 고르기',f11,'ink','mm')
    return im
def chamfer(d,x,y,w,h,c,fill,cut=8):
    pts=[(x+cut,y),(x+w,y),(x+w,y+h-cut),(x+w-cut,y+h),(x,y+h),(x,y+cut)]; d.polygon(pts,fill=C[fill],outline=C[c])
def mock_panel():
    im,d=img(); d.rectangle([0,0,W,H],fill='#17151f')
    for x in range(0,W,24): d.line([x,0,x,H],fill='#1d1a27')
    for yy in range(0,H,30): d.line([0,yy,W,yy],fill='#1d1a27')
    chamfer(d,6,10,228,408,'teal','navy',10)
    d.polygon([(16,10),(150,10),(140,30),(6,30),(6,20)],fill=C['teal']); T(d,(14,20),'선장 프로필',f14,'navy','lm')
    d.rectangle([212,16,226,28],outline=C['teal']); T(d,(219,22),'<',f9,'teal','mm')
    px,py=16,40; d.rectangle([px,py,px+55,py+63],fill='#1b1924',outline=C['teald'])
    T(d,(px+28,py+32),'초상',f9,'#5d5a6e','mm')
    T(d,(80,48),'교섭가',f14,'ink','lm'); T(d,(80,64),'보조 수색대원',f9,'tealb','lm'); T(d,(80,76),'전쟁 피난민',f9,'mute','lm')
    for i,(lab,val) in enumerate([('교섭','45'),('탐색','30')]):
        bx=80+i*70; d.rectangle([bx,86,bx+64,103],outline=C['pline']); T(d,(bx+4,91),lab,f7,'mute','lm'); T(d,(bx+60,96),val,f11b,'amber','rm')
    T(d,(16,114),'직업 역할',f9,'tealb','lm')
    roles=[('negotiation','주 직업','전투'),('negotiation','주 직업','현장'),('survey','보조','수색')]
    for i,(ic,top,lab) in enumerate(roles):
        bx=16+i*72; d.rectangle([bx,122,bx+65,157],fill='#1b1924',outline=C['amber'] if i<2 else C['pline'])
        d.rectangle([bx+4,126,bx+21,143],outline=C['teald']); icon(d,bx+7,129,ic,'amber' if i<2 else 'tealb'); T(d,(bx+25,130),top,f7,'mute','lm'); T(d,(bx+25,142),lab,f9,'ink','lm')
    T(d,(16,168),'숙련',f9,'tealb','lm')
    sk=[('조종',10),('탐색',30),('전투',10),('공학',10),('의술',10),('교섭',45),('교감',10)]
    yy=176
    for n,v in sk:
        T(d,(18,yy+4),n,f9,'ink','lm'); bx=50; d.rectangle([bx,yy,bx+150,yy+7],fill='#1b1924',outline='#3a3650')
        d.rectangle([bx+1,yy+1,bx+1+int(148*v/50),yy+6],fill=C['amber'] if v>=30 else C['teal'])
        T(d,(222,yy+4),str(v),f9,'ink','rm'); yy+=13
    T(d,(16,yy+8),'세력 관계',f9,'tealb','lm'); yy+=16
    fac=[('Vela',0),('Outriders',0),('Helion',-2),('Ashline',2),('Choir',0),('Corsairs',0)]
    for i,(n,v) in enumerate(fac):
        cx=16+(i%3)*72; cy=yy+(i//3)*44
        d.rectangle([cx,cy,cx+65,cy+38],fill='#1b1924',outline=C['pline']); T(d,(cx+33,cy+8),n,f7,'ink','mm')
        # vertical thermometer like gauge
        gx=cx+29; d.rectangle([gx,cy+14,gx+7,cy+34],outline='#3a3650')
        mid=cy+24; top=mid-int(v*5)
        col=C['redl'] if v<0 else (C['green'] if v>0 else C['mute'])
        if v!=0: d.rectangle([gx+2,min(mid,top),gx+5,max(mid,top)],fill=col)
        d.line([gx-2,mid,gx+9,mid],fill=C['mute'])
        T(d,(cx+10,cy+24),'-' if v<0 else ('+' if v>0 else '='),f9,col,'mm')
    d.rectangle([16,394,108,412],outline=C['pline']); T(d,(62,403),'다시 답하기',f9,'mute','mm')
    d.rectangle([116,394,224,412],fill='#2e1d12',outline=C['amber']); T(d,(170,403),'함선 고르기',f11,'amber','mm')
    return im
out=os.environ.get('OUT_DIR','./out/').rstrip('/')+'/'; os.makedirs(out,exist_ok=True)
for n,fn in [('px-question',mock_question),('px-record',mock_record),('px-panel',mock_panel)]:
    im=fn(); im.save(out+n+'-1x.png'); im.resize((W*2,H*2),Image.NEAREST).save(out+n+'.png')
s=Image.new('RGB',(W*2*3+40,H*2),'#10131c')
for i,n in enumerate(['px-question','px-record','px-panel']): s.paste(Image.open(out+n+'.png'),(i*(W*2+20),0))
s.save(out+'all.png'); print('ok')
