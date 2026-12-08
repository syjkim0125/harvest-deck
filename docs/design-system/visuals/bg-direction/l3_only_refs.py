# L preview 3 (2026-12-08): the question and registry screens built only from the user's references 3 and 4.
# User: "L시안의 3번 4번 이미지로만 지금의 선택과 직업 이런 것들이 나오게 할 수는 없어? 기존 이미지들은 쓰지 말고".
# The scene crops are an AUTOMATIC SHRINK of the references (area average + 48 colours): layout and mood preview only,
# not a game asset under PIXEL-ART-01; the people in them go through the CHAR gates if adopted.
# Everything else (cards, panels, bars, icons, button) is drawn in code in the references' UI style; no DEV-021 capture.
# Pixel labels use Galmuri, question and answer body text uses Noto Sans KR at screen resolution (DEV-021 option C).
# FONT_DIR=../../../../game/art/font-pixel NOTO=../../../../game/art/opening/NotoSansKR-Medium.ttf [ANIM=1] python3 l3_only_refs.py
from PIL import Image, ImageDraw, ImageFont
import os, math, importlib.util
HERE=os.path.dirname(os.path.abspath(__file__))
def load(name):
    spec=importlib.util.spec_from_file_location(name,os.path.join(HERE,name+'.py')); m=importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m
M=load('mock'); PZ=load('pixelize_l')
NOTO=os.environ.get('NOTO','../../../../game/art/opening/NotoSansKR-Medium.ttf')
OUT=os.environ.get('OUT_DIR','.').rstrip('/')+'/'
W,H,K=M.W,M.H,M.K
hx=M.hx
U={k:hx(v) for k,v in dict(bg0='#100d1c',bg1='#171427',bg2='#1f1a33',panel='#25293b',panel2='#1b1e2e',line='#283a49',cyan='#45c2c8',cyan2='#2a6f7a',
 gold='#f0b44c',gold2='#f8e39f',gold3='#a8661a',rose='#5c383b',rose2='#803a3a',cream='#efe3cf',mute='#8d8aa6',bar='#f6a86d',bardim='#314258',
 lock='#141633',red='#e0453c').items()}
for k,v in U.items(): M.P['u_'+k]=v

def scene(ref,box,w,f):
    # box: crop of the reference in its own pixels (x0,y0,x1,y1), shrunk to width w
    im=Image.open(os.path.join(HERE,'refs',ref)).convert('RGB').crop(box)
    h=round(im.height*w/im.width)
    p=im.resize((w,h),Image.BOX).quantize(48,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert('RGB')
    return PZ.animate_band(p,f) if f else p

def floor(c,y0):
    # continuation of the references' dark purple floor: banded, dithered toward the bottom
    for y in range(y0,H):
        t=(y-y0)/(H-y0)
        for x in range(W):
            l=int(t*2+M.BAYER[y%4][x%4]/16.0-0.3)
            c.px[x,y]=(U['bg2'],U['bg1'],U['bg0'])[max(0,min(2,l))]

def frame(c,x0,y0,x1,y1,border,fill='u_panel',corner=2,glow=None):
    c.r(x0+corner,y0,x1-corner,y1,fill); c.r(x0,y0+corner,x1,y1-corner,fill)
    c.hl(x0+corner,x1-corner,y0,border); c.hl(x0+corner,x1-corner,y1,border)
    c.vl(x0,y0+corner,y1-corner,border); c.vl(x1,y0+corner,y1-corner,border)
    for i in range(1,corner): c.p(x0+i,y0+corner-i,border); c.p(x1-i,y0+corner-i,border); c.p(x0+i,y1-corner+i,border); c.p(x1-i,y1-corner+i,border)
    if glow:
        c.hl(x0+corner,x1-corner,y0-1,glow); c.hl(x0+corner,x1-corner,y1+1,glow); c.vl(x0-1,y0+corner,y1-corner,glow); c.vl(x1+1,y0+corner,y1-corner,glow)

class Body:
    # smooth body text, drawn after the k-scale at screen resolution
    def __init__(s): s.items=[]
    def add(s,x,y,t,size,col): s.items.append((x,y,t,size,col))
    def draw(s,big):
        d=ImageDraw.Draw(big)
        for x,y,t,size,col in s.items:
            f=ImageFont.truetype(NOTO,size*K); d.text((x*K,y*K),t,font=f,fill=col)
def wrap(t,width,size):
    f=ImageFont.truetype(NOTO,size*K); out=[]; line=''
    for word in t.split(' '):
        cand=(line+' '+word).strip()
        if f.getlength(cand)/K>width and line: out.append(line); line=word
        else: line=cand
    out.append(line); return out

Q='소행성대 깊은 곳에서 구조 신호가 깜빡인다. 연료는 왕복 한 번 분량.'
OPTS=['바로 들어간다. 길은 내가 낸다','드론을 먼저 띄워 정체를 확인한다','의료 키트를 챙긴다. 누가 다쳤을 수 있다','통신부터 건다. 신호 주인이 누구지?']

def question(f=0,sel=1):
    c=M.C(fill=U['bg1']); body=Body()
    sc=scene('ref3.png',(110,0,1240,670),W,f)          # woman at the desk + hologram, above the portrait row
    c.im.paste(sc,(0,0)); top=sc.height
    floor(c,top)
    c.hl(0,W-1,top,'u_rose'); c.hl(0,W-1,top+1,'u_bg0')
    # progress dots like the reference's portrait dots: 5 questions
    for i in range(5):
        x=W//2-24+i*12
        col='u_gold' if i==0 else 'u_rose'
        c.r(x,top+6,x+3,top+8,col); c.r(x+5,top+6,x+6,top+8,col if i==0 else 'u_bg0')
    c.t(W//2,top+12,'질문 1 / 5','f9','u_mute',anchor='ma')
    # hologram text panel
    y=top+30; lines=wrap(Q,W-36,10); ph=22+len(lines)*15+10
    frame(c,8,y,W-9,y+ph,'u_cyan2','u_panel2',3)
    c.hl(11,W-12,y+14,'u_line'); c.t(14,y+3,'수신: 조난 신호','f9','u_cyan')
    for i in range(3): c.p(W-16+i*3-6,y+7,'u_cyan')
    for i,l in enumerate(lines): body.add(15,y+21+i*15,l,10,U['cream'])
    y+=ph+16
    # answer cards in the style of the reference's portrait cards
    for i,o in enumerate(OPTS):
        ls=wrap(o,W-62,10); h=max(50,len(ls)*15+20); s=i==sel
        pulse=(f//3)%2==0
        frame(c,8,y,W-9,y+h,'u_gold2' if s else 'u_rose','u_bg2' if s else 'u_panel',3,glow=('u_gold' if pulse else 'u_gold3') if s else None)
        bx,by=16,y+h//2-8
        frame(c,bx,by,bx+16,by+16,'u_gold' if s else 'u_cyan2','u_bg0',2)
        c.t(bx+9,by+4,'ABCD'[i],'f9','u_gold2' if s else 'u_cyan',anchor='ma')
        for j,l in enumerate(ls): body.add(42,y+(h-len(ls)*15)//2+j*15-1,l,10,U['gold2'] if s else U['cream'])
        c.r(W-22,y+h//2-1,W-20,y+h//2+1,'u_gold' if s else 'u_rose')
        y+=h+14
    # confirm hint as the reference's long button
    y=max(y,H-60)
    frame(c,40,y+4,W-41,y+26,'u_gold3','u_bg2',3)
    c.t(W//2,y+10,'한 번 더 누르면 확정','f11','u_gold2',anchor='ma')
    for k_ in range(3): c.p(W-58+k_*3,y+15,'u_gold'); c.p(W-57+k_*3,y+14,'u_gold'); c.p(W-57+k_*3,y+16,'u_gold')
    big=c.im.resize((W*K,H*K),Image.NEAREST); body.draw(big); return big

JOBS=[('pilot','조종사'),('scout','수색대원'),('vanguard','돌격대원'),('engineer','엔지니어'),('medic','의무관'),('envoy','교섭가')]
SKILLS=[('조종',10),('탐색',10),('전투',25),('공학',15),('의술',10),('교섭',45),('교감',10)]
FACT=[('Vela',0,'중립'),('Outriders',0,'중립'),('Helion',0,'중립'),('Ashline',0,'중립'),('Choir',0,'중립'),('Corsairs',-20,'경계')]

def record(f=0):
    c=M.C(fill=U['bg1'])
    sc=scene('ref4.png',(0,70,800,712),W,f)          # the captain at the desk with the lantern and the radar
    c.im.paste(sc,(0,0)); top=sc.height
    floor(c,top); c.hl(0,W-1,top,'u_rose'); c.hl(0,W-1,top+1,'u_bg0')
    y=top+6
    c.t(10,y,'선장 등록부','f11b','u_gold2'); c.t(W-10,y+1,'항구 정비창의 아이','f9','u_mute',anchor='ra')
    y+=16
    # job row = the reference's portrait row: main gold, support cyan, hidden locked
    cw=36; gap=4; x=(W-(7*cw+6*gap))//2
    for i in range(7):
        x0=x+i*(cw+gap)
        if i<6:
            key,name=JOBS[i]; main=key=='envoy'; sup=key=='vanguard'
            frame(c,x0,y,x0+cw-1,y+40,'u_gold2' if main else ('u_cyan' if sup else 'u_line'),'u_bg2' if (main or sup) else 'u_panel',3,glow=('u_gold' if (f//3)%2==0 else 'u_gold3') if main else None)
            M.icon(c,x0+cw//2-4,y+8,key,'u_gold' if main else ('u_cyan' if sup else 'u_mute'))
            c.t(x0+cw//2,y+22,name,'f7','u_cream' if (main or sup) else 'u_mute',anchor='ma')
            tag='주' if main else ('보조' if sup else '')
            if tag: c.t(x0+cw//2,y+31,tag,'f7','u_gold' if main else 'u_cyan',anchor='ma')
        else:
            frame(c,x0,y,x0+cw-1,y+40,'u_line','u_lock',3)
            lx=x0+cw//2-3
            M.C.ring(c,lx+3,y+15,2,3,'u_mute',lambda xx,yy:yy<=y+15)
            c.r(lx,y+16,lx+6,y+22,'u_mute'); c.p(lx+3,y+18,'u_lock'); c.p(lx+3,y+19,'u_lock')
            c.t(x0+cw//2,y+28,'???','f7','u_mute',anchor='ma')
    y+=48
    # skills panel = the reference's stat panel (icon + segmented bars)
    ph=16+7*13+4
    frame(c,8,y,W-9,y+ph,'u_cyan2','u_panel',3); c.t(14,y+3,'숙련','f9','u_cyan'); c.hl(11,W-12,y+13,'u_line')
    for i,(n,v) in enumerate(SKILLS):
        yy=y+19+i*13; c.t(14,yy-1,n,'f9','u_cream')
        for s in range(20):
            on=s<v//5
            c.r(44+s*9,yy+1,44+s*9+6,yy+6,'u_bar' if on else 'u_bardim')
        c.t(W-14,yy-1,str(v),'f9','u_gold2',anchor='ra')
    y+=ph+8
    # faction panel in the same style (the references have none)
    ph=16+6*13+4
    frame(c,8,y,W-9,y+ph,'u_cyan2','u_panel',3); c.t(14,y+3,'세력 관계','f9','u_cyan'); c.hl(11,W-12,y+13,'u_line')
    for i,(n,v,lab) in enumerate(FACT):
        yy=y+19+i*13; c.t(14,yy-1,n,'f9','u_cream')
        band=-1 if v<=-20 else 0
        for s in range(5):
            lit=s-2==band
            c.r(110+s*24,yy+1,110+s*24+20,yy+6,('u_red' if band<0 else 'u_cyan') if lit else 'u_bardim')
        c.t(W-14,yy-1,lab,'f9','u_red' if band<0 else 'u_mute',anchor='ra')
    y+=ph+10
    # buttons: retry + the reference's long arrow button as "hold to sign"
    frame(c,8,y,78,y+24,'u_rose','u_bg2',3); c.t(43,y+6,'다시 답하기','f9','u_cream',anchor='ma')
    frame(c,86,y,W-9,y+24,'u_gold2','u_bg2',3,glow='u_gold3')
    c.t((86+W-9)//2-6,y+5,'길게 눌러 서명','f11','u_gold2',anchor='ma')
    for k_ in range(2):
        ax=W-30+k_*6
        for d in range(4): c.p(ax+d,y+8+d,'u_gold'); c.p(ax+d,y+16-d,'u_gold')
    big=c.im.resize((W*K,H*K),Image.NEAREST); return big

if __name__=='__main__':
    question().reduce(2).save(OUT+'L3-question.png'); record().reduce(2).save(OUT+'L3-record.png')
    if os.environ.get('ANIM'):
        for n,fn in (('question',question),('record',record)):
            fr=[fn(i).reduce(2) for i in range(12)]
            fr[0].save(OUT+f'L3-{n}-anim.webp',save_all=True,append_images=fr[1:],duration=125,loop=0,lossless=True)
    print('ok')
