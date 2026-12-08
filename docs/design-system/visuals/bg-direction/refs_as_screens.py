# Preview 4 (2026-12-08): the user's references used as the screens themselves.
# User: "선장 등록하는 것도 참고1, 참고2 이미지들을 그대로 픽셀화 해줄 수 있어? 그리고 지금의 L에 있는 3,4번 이미지들은
# 첫 번째 동료를 고르는 화면으로 … 저 이미지 자체를 그대로 게임에 녹여줘 … 모두 움직임을 넣어".
# AUTOMATIC SHRINK of AI pictures (area average + 64 colours) -> preview only: under PIXEL-ART-01 and the CHAR gates this
# is not a game asset until the user grants an exception. What is drawn in code: the live values written into the
# pictures' own boxes (question text, answers, registry values, bars, faction cells, stamp) and the motion overlays.
# FONT_DIR=../../../../game/art/font-pixel NOTO=../../../../game/art/opening/NotoSansKR-Medium.ttf [ANIM=1] python3 refs_as_screens.py
from PIL import Image, ImageDraw, ImageFont
from collections import Counter
import os, math, random, importlib.util
HERE=os.path.dirname(os.path.abspath(__file__))
spec=importlib.util.spec_from_file_location('mock',os.path.join(HERE,'mock.py')); M=importlib.util.module_from_spec(spec); spec.loader.exec_module(M)
NOTO=os.environ.get('NOTO','../../../../game/art/opening/NotoSansKR-Medium.ttf')
OUT=os.environ.get('OUT_DIR','.').rstrip('/')+'/'
W,H,K=292,633,4
GF={n:ImageFont.truetype(M.FD+f,s) for n,(f,s) in dict(f11=('Galmuri11.ttf',12),f11b=('Galmuri11-Bold.ttf',12),f9=('Galmuri9.ttf',10)).items()}

def shrink(ref,h=H,colors=64):
    im=Image.open(os.path.join(HERE,'refs',ref)).convert('RGB')
    w=round(im.width*h/im.height)
    return im.resize((w,h),Image.BOX).quantize(colors,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert('RGB')

def fill_of(im,box):
    # the box's own background: its most common colour
    x0,y0,x1,y1=box
    return Counter(im.crop((x0,y0,x1+1,y1+1)).getdata()).most_common(1)[0][0]
def clear(im,box,col=None):
    col=col or fill_of(im,box); ImageDraw.Draw(im).rectangle(box,fill=col); return col

class Smooth:
    def __init__(s): s.items=[]
    def add(s,x,y,t,size,col): s.items.append((x,y,t,size,col))
    def draw(s,big,dx):
        d=ImageDraw.Draw(big)
        for x,y,t,size,col in s.items: d.text(((x-dx)*K,y*K),t,font=ImageFont.truetype(NOTO,size*K),fill=col)

def overlay_motion(im,f,steam=None,blink=None,seed=1):
    # code motion on top of the picture: warm lights breathe, window lights blink, hologram/monitor glints, steam rises
    px=im.load(); w,h=im.size
    warm=(0,5,9,5,0,-4,-7,-4,0,4,7,4)[f%12]; rnd=random.Random(seed*100+f//3)
    for y in range(h):
        for x in range(w):
            r,g,b=px[x,y]
            if r>200 and g>130 and b<150: px[x,y]=(min(255,r+warm),max(0,min(255,g+warm)),b)
            elif r>160 and g>120 and b<110 and rnd.random()<0.05: px[x,y]=(r*2//3,g*2//3,b*2//3)
            elif b>r+25 and g>r and b>110:
                k=(f%12==7)*-14; px[x,y]=(r,max(0,g+k),max(0,b+k))
    if blink:
        x,y,r_=blink; on=(f//2)%3!=2
        d=ImageDraw.Draw(im)
        if on: d.ellipse((x-r_,y-r_,x+r_,y+r_),fill=(255,90,80)); px[x,y]=(255,240,220)
    if steam:
        sx,sy=steam
        for k in range(3):
            ph=(f*2+k*8)%24
            for j in range(5):
                yy=sy-ph-j; xx=sx+k*4+int(round(math.sin((yy+k*3)*0.35)*1.5))
                if 0<=xx<w and 0<=yy<h:
                    a=0.5 if j<2 and ph<14 else 0.25; r,g,b=px[xx,yy]
                    px[xx,yy]=(int(r+(200-r)*a),int(g+(205-g)*a),int(b+(210-b)*a))
    return im

# ---------------- captain question (reference 2) ----------------
Q='소행성대 깊은 곳에서 구조 신호가 깜빡인다. 연료는 왕복 한 번 분량.'
OPTS=['바로 들어간다. 길은 내가 낸다','드론을 먼저 띄워 정체를 확인한다','의료 키트를 챙긴다. 누가 다쳤을 수 있다','통신부터 건다. 신호 주인이 누구지?']
def question(f=0,sel=1,qn=1,caption='수신: 조난 신호'):
    im=shrink('ref2.png'); d=ImageDraw.Draw(im); d.fontmode='1'; sm=Smooth(); CX=8
    ink=(226,231,224); amber=(242,180,90)
    bg=clear(im,(120,89,194,102)); d.text((157,90),f'질문 {qn} / 5',font=GF['f11'],fill=(232,190,170),anchor='ma')
    clear(im,(76,252,176,266)); d.text((78,253),caption,font=GF['f9'],fill=(120,230,150))
    clear(im,(53,297,290,329));
    for i,l in enumerate(['소행성대 깊은 곳에서 구조 신호가 깜빡인다.','연료는 왕복 한 번 분량.']): sm.add(58,298+i*15,l,10,ink)
    for i,o in enumerate(OPTS):
        y0=342+i*29
        clear(im,(77,y0+3,290,y0+20))
        if i==sel:
            d.rectangle((48,y0,294,y0+23),outline=amber)
            d.rectangle((47,y0-1,295,y0+24),outline=(150,100,40) if (f//3)%2 else amber)
        sm.add(82,y0+4,o,10,amber if i==sel else ink)
    clear(im,(88,465,256,481)); d.text((172,466),'한 번 더 누르면 확정',font=GF['f11'],fill=(210,170,170),anchor='ma')
    overlay_motion(im,f,steam=(14,480),blink=(202,186,3),seed=2)
    im=im.crop((CX,0,CX+W,H)); big=im.resize((W*K,H*K),Image.NEAREST); sm.draw(big,CX); return big

# ---------------- captain registry (reference 1) ----------------
SAMPLE=dict(name='이름 없음',main='수색대원',sup='조종사',origin='해적선 잡일꾼',
 skills=[24,42,10,16,13,10,10],
 factions=[('Vela',0),('Outriders',0),('Helion',-15),('Ashline',0),('Choir',0),('Corsairs',30)])
def band_of(v):
    if v<=-60: return -2,'적대'
    if v<=-20: return -1,'경계'
    if v<20: return 0,'중립'
    if v<60: return 1,'호의'
    return 2,'우호'
def record(f=0,s=SAMPLE):
    im=shrink('ref1.png'); d=ImageDraw.Draw(im); d.fontmode='1'; CX=32
    ink=(52,40,36); red=(168,48,44)
    for (y0,y1),v in zip(((144,157),(164,177),(183,196),(203,217)),(s['name'],s['main'],s['sup'],s['origin'])):
        clear(im,(188,y0,286,y1)); d.text((191,(y0+y1)//2+1),v,font=GF['f11'],fill=ink,anchor='lm')
    paper=fill_of(im,(100,458,200,468))
    for i,v in enumerate(s['skills']):
        yc=255+i*14
        clear(im,(102,yc-5,288,yc+5),paper)
        for k in range(17):
            x=103+round(k*8.9); lit=k<round(v/5)
            d.rectangle((x,yc-3,x+6,yc+3),fill=red if lit else (222,212,190))
        d.text((286,yc+1),str(v),font=GF['f11'],fill=ink,anchor='rm')
    for i,(n,v) in enumerate(s['factions']):
        yc=379+i*14
        clear(im,(143,yc-6,288,yc+6),paper)
        b,lab=band_of(v)
        for c in range(5):
            x=145+c*19; lit=c-2==b
            col=((168,48,44) if b<0 else ((70,130,110) if b>0 else (120,110,92))) if lit else (222,212,190)
            d.rectangle((x,yc-4,x+15,yc+4),fill=col,outline=(196,184,160))
        d.text((286,yc+1),lab,font=GF['f11'],fill=red if b<0 else ((40,110,90) if b>0 else ink),anchor='rm')
    clear(im,(230,479,278,495),paper)
    d.rectangle((228,477,280,497),outline=red); d.rectangle((230,479,278,495),outline=red)
    d.text((254,487),s['main'],font=GF['f11'],fill=red,anchor='mm')
    overlay_motion(im,f,steam=(30,548),seed=3)
    im=im.crop((CX,0,CX+W,H)); return im.resize((W*K,H*K),Image.NEAREST)

# ---------------- first companion (references 3 and 4) ----------------
def companion(ref,f=0,frames=24,start=0.0,end=1.0):
    # the wide picture at full screen height; the view slides sideways (a swipe in the game) across its width
    im=shrink(ref,H,64)
    t=(1-math.cos(math.pi*(f%frames)/(frames-1)))/2 if frames>1 else 0
    x=round((im.width-W)*(start+(end-start)*t))
    fr=overlay_motion(im.copy(),f,seed=4).crop((x,0,x+W,H))
    return fr.resize((W*K,H*K),Image.NEAREST)

if __name__=='__main__':
    question().reduce(2).save(OUT+'R2-question.png'); record().reduce(2).save(OUT+'R1-record.png')
    for n,ref in (('C3','ref3.png'),('C4','ref4.png')):
        for i,(a,b) in enumerate(((0.0,0.0),(0.55,0.55),(1.0,1.0))):
            companion(ref,0,1,a,b).reduce(2).save(OUT+f'{n}-companion-{"lmr"[i]}.png')
    if os.environ.get('ANIM'):
        for n,fn in (('R2-question',question),('R1-record',record)):
            fr=[fn(i).reduce(2) for i in range(12)]
            fr[0].save(OUT+n+'-anim.webp',save_all=True,append_images=fr[1:],duration=125,loop=0,lossless=True)
        for n,ref in (('C3','ref3.png'),('C4','ref4.png')):
            fr=[companion(ref,i,28).reduce(4) for i in range(28)]
            fr+=fr[::-1][1:-1]
            fr[0].save(OUT+f'{n}-companion-anim.webp',save_all=True,append_images=fr[1:],duration=110,loop=0,quality=70)
    print('ok')
