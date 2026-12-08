# Background direction candidates (2026-12-08, undecided): code-native pixels, no AI raster, no downsampling of the references.
# Native grid 292x633 = a 390x844 DPR3 phone at k=4 (the DEV-021 capture size). The UI panels are pasted from the
# DEV-021 game captures (impl/), so only the background, the step sign and the hologram are new.
# P = portrait room behind the current UI (user refs 1-2), L = scene with a seated figure + hologram (user refs 3-4).
# The seated figure and the bust are featureless placeholders: any real character goes through the CHAR gates.
# FONT_DIR=<game/art/font-pixel/> CAP_DIR=<dev-021/impl/> OUT_DIR=. python3 mock.py
from PIL import Image, ImageDraw, ImageFont
import os, math, random
FD=os.environ.get('FONT_DIR','../../../../game/art/font-pixel/').rstrip('/')+'/'
CAP=os.environ.get('CAP_DIR','../dev-021/impl/').rstrip('/')+'/'
OUT=os.environ.get('OUT_DIR','.').rstrip('/')+'/'
W,H,K=292,633,4
def hx(s): s=s.lstrip('#'); return tuple(int(s[i:i+2],16) for i in (0,2,4))
P={k:hx(v) for k,v in dict(
 w0='#151c1e',w1='#1d2729',w2='#233033',w3='#2c3b3e',w4='#38494c',seam='#10161 7'.replace(' ',''),rivet='#45585b',
 pipe0='#2c2238',pipe1='#4d3c5e',pipe2='#6e5a86',
 m0='#22252b',m1='#3a3d44',m2='#555a63',m3='#7d838a',m4='#a9aeb4',
 br0='#5a3f22',br1='#8a6a3a',br2='#c79a52',
 bulb0='#f2b45a',bulb1='#ffd88a',bulb2='#fff3cf',
 mar0='#2e1014',mar1='#4a1a20',mar2='#6e262c',mar3='#94383a',mar4='#c2564e',
 tan0='#8a7a62',tan1='#c9b89a',tan2='#e6dcc4',
 g0='#14281a',g1='#1f3d24',g2='#2f5a30',g3='#4f8a40',g4='#86b85a',
 wd0='#24160f',wd1='#3a2619',wd2='#553722',wd3='#6e4a2e',wd4='#8f6640',
 sky0='#0d0c1c',sky1='#16142e',sky2='#221d46',sky3='#33295f',sky4='#4a3a86',
 pl0='#3a2a66',pl1='#5a3f94',pl2='#7a5ab8',
 city0='#0a0a16',city1='#141327',lit0='#ffcf6a',lit1='#ff7ab0',lit2='#6ae0ff',
 h0='#0b2a30',h1='#145058',h2='#1f7f88',h3='#45c2c8',h4='#9ff3f0',
 teal0='#0f2622',teal1='#1d4a40',teal2='#3aa58a',teal3='#8fe3cf',
 ink='#d7dcdc',mute='#8d9496',amber='#f2b45a',amberbg='#2e1d12',red='#e0453c',
 cream='#e8dfcb',steam0='#4a5559',steam1='#66737a',shadow='#0b0f10').items()}
BAYER=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
def mix(a,b,t): return tuple(int(round(a[i]+(b[i]-a[i])*t)) for i in range(3))
WARM=hx('#f0a040')
FN={n:ImageFont.truetype(FD+f,s) for n,(f,s) in dict(f11=('Galmuri11.ttf',12),f11b=('Galmuri11-Bold.ttf',12),f9=('Galmuri9.ttf',10),f7=('Galmuri7.ttf',8)).items()}

class C:
    def __init__(s,w=W,h=H,fill=P['w2']):
        s.im=Image.new('RGB',(w,h),fill); s.px=s.im.load(); s.d=ImageDraw.Draw(s.im); s.d.fontmode='1'; s.w,s.h=w,h
    def p(s,x,y,c):
        if 0<=x<s.w and 0<=y<s.h: s.px[x,y]=P[c] if isinstance(c,str) else c
    def r(s,x0,y0,x1,y1,c):
        for y in range(max(0,y0),min(s.h,y1+1)):
            for x in range(max(0,x0),min(s.w,x1+1)): s.px[x,y]=P[c] if isinstance(c,str) else c
    def hl(s,x0,x1,y,c): s.r(x0,y,x1,y,c)
    def vl(s,x,y0,y1,c): s.r(x,y0,x,y1,c)
    def disc(s,cx,cy,rx,ry,c,cond=None):
        for y in range(int(cy-ry)-1,int(cy+ry)+2):
            for x in range(int(cx-rx)-1,int(cx+rx)+2):
                if ((x-cx)/rx)**2+((y-cy)/ry)**2<=1.0 and (cond is None or cond(x,y)): s.p(x,y,c)
    def ring(s,cx,cy,r0,r1,c,cond=None):
        for y in range(int(cy-r1)-1,int(cy+r1)+2):
            for x in range(int(cx-r1)-1,int(cx+r1)+2):
                d=math.hypot(x-cx,y-cy)
                if r0<=d<=r1 and (cond is None or cond(x,y)): s.p(x,y,c)
    def t(s,x,y,txt,f,c,anchor='la'): s.d.text((x,y),txt,font=FN[f],fill=P[c] if isinstance(c,str) else c,anchor=anchor)
    def tw(s,txt,f): return int(FN[f].getlength(txt))

# ---------- wall and light ----------
def wall(c,bot_dark=548,top=0):
    for y in range(top,c.h):
        for x in range(c.w):
            px=x%36
            col='w2'
            if px==0: col='seam'
            elif px==1: col='w3'
            elif px==35: col='w1'
            if y in (258,520): col='seam'
            elif y in (259,521): col='w3'
            c.p(x,y,col)
    for x0 in range(0,c.w,36):
        for y0 in (262,524,12):
            c.p(x0+4,y0,'rivet'); c.p(x0+4,y0+1,'w0'); c.p(x0+31,y0,'rivet'); c.p(x0+31,y0+1,'w0')
    # darker toward the floor, dithered band
    for y in range(bot_dark-8,c.h):
        for x in range(c.w):
            if y>=bot_dark or BAYER[y%4][x%4]<(y-(bot_dark-8))*2:
                c.px[x,y]=mix(c.px[x,y],P['shadow'],0.35)

def glow(c,cx,cy,r,strength=1.0,col=WARM,ry=None):
    ry=ry or r
    for y in range(int(cy-ry),int(cy+ry)+1):
        for x in range(int(cx-r),int(cx+r)+1):
            if not(0<=x<c.w and 0<=y<c.h): continue
            d=math.hypot((x-cx)/r,(y-cy)/ry)
            if d>=1: continue
            v=(1-d)*3.0*strength+BAYER[y%4][x%4]/16.0-0.5
            lv=max(0,min(3,int(v)))
            if lv: c.px[x,y]=mix(c.px[x,y],col,(0.10,0.19,0.28)[lv-1])

# ---------- props ----------
def pipe(c,y=6):
    c.r(0,y,c.w-1,y+5,'pipe1'); c.hl(0,c.w-1,y,'pipe2'); c.hl(0,c.w-1,y+5,'pipe0')
    for x in range(16,c.w,64):
        c.r(x,y-2,x+3,y+7,'m1'); c.vl(x,y-2,y+7,'m2'); c.p(x+1,y+2,'m3')

def lamp(c,x,top,cy,f=0):
    c.vl(x,top,cy-16,'m0'); c.vl(x+1,top,cy-16,'m1')
    c.r(x-2,cy-17,x+3,cy-15,'br0')
    for i in range(14):            # shade, lit rim on the left
        w=3+int(i*1.15)
        c.hl(x-w+1,x+w,cy-15+i,'br1'); c.p(x-w+1,cy-15+i,'br0'); c.p(x+w,cy-15+i,'br0')
        c.hl(x-w+2,x-w+3,cy-15+i,'br2')
        if i>9: c.hl(x+w-3,x+w-1,cy-15+i,'br0')
    c.hl(x-16,x+17,cy-1,'br0')
    on=f%12 not in (7,)
    c.disc(x+0.5,cy+4,7,6,'bulb0'); c.disc(x+0.5,cy+3.5,5,4.5,'bulb1' if on else 'bulb0'); c.disc(x+0.5,cy+2.5,2.5,2,'bulb2' if on else 'bulb1')
    for gx in (x-4,x+5): c.vl(gx,cy,cy+9,'br0')   # cage
    c.vl(x+0,cy+5,cy+10,'br0'); c.hl(x-5,x+6,cy+10,'br0'); c.r(x-1,cy+11,x+2,cy+12,'br0')

def ivy(c,x0,y0,length,seed):
    rnd=random.Random(seed)
    x=x0
    for y in range(y0,y0+length):
        x+=rnd.choice((0,0,0,1,-1)); c.p(x,y,'g1')
        if y%5==rnd.randint(0,4):
            sx=x+rnd.choice((-3,2))
            for dy in range(3):
                for dx in range(3):
                    if (dx,dy)!=(0,0) and (dx,dy)!=(2,2): c.p(sx+dx,y+dy,'g3' if dy==0 else 'g2')
            c.p(sx+1,y,'g4')

def screen_small(c,x0,y0,w,h,f=0):
    c.r(x0,y0,x0+w-1,y0+h-1,'m1'); c.r(x0+1,y0+1,x0+w-2,y0+h-2,'m0'); c.r(x0+3,y0+3,x0+w-4,y0+h-4,'teal0')
    c.hl(x0+1,x0+w-2,y0,'m2')
    for i in range(w-8):           # waveform
        x=x0+4+i; yy=y0+h//2-2+int(round(math.sin((i+f*2)*0.55)*2*(1 if 6<i<w-16 else 0.3)))
        c.p(x,yy,'teal2'); c.p(x,yy+1,'teal1')
    for j in range(4):             # signal bars
        bh=2+j*2; on=j<=(f//3)%4
        c.r(x0+w-14+j*3,y0+h-5-bh,x0+w-13+j*3,y0+h-5,'teal3' if on else 'teal1')

def city(c,x0,y0,x1,y1,f=0,seed=3,inside=lambda x,y:True):
    rnd=random.Random(seed)
    for y in range(y0,y1+1):       # sky bands, dithered
        t=(y-y0)/max(1,y1-y0); lv=t*4
        for x in range(x0,x1+1):
            if not inside(x,y): continue
            l=int(lv+BAYER[y%4][x%4]/16.0-0.5); l=max(0,min(4,l))
            c.p(x,y,('sky0','sky1','sky2','sky3','sky4')[l])
    for i in range(int((x1-x0)*(y1-y0)/180)):
        sx,sy=rnd.randint(x0,x1),rnd.randint(y0,y0+(y1-y0)//2)
        if inside(sx,sy): c.p(sx,sy,'ink' if rnd.random()<0.3 else 'mute')
    # planet
    pcx,pcy,pr=x0+(x1-x0)*0.72,y0+(y1-y0)*0.32,(x1-x0)*0.22
    c.disc(pcx,pcy,pr,pr,'pl0',lambda x,y:inside(x,y))
    c.disc(pcx-pr*0.25,pcy-pr*0.25,pr*0.8,pr*0.8,'pl1',lambda x,y:inside(x,y) and math.hypot(x-pcx,y-pcy)<=pr)
    c.disc(pcx-pr*0.45,pcy-pr*0.45,pr*0.35,pr*0.35,'pl2',lambda x,y:inside(x,y) and math.hypot(x-pcx,y-pcy)<=pr)
    # towers: back row then front row
    for row,col,hmin,hmax in ((0,'city1',0.25,0.55),(1,'city0',0.1,0.4)):
        x=x0-rnd.randint(0,6)
        while x<x1:
            tw=rnd.randint(5,12); th=int((y1-y0)*rnd.uniform(hmin,hmax))
            top=y1-th
            for yy in range(top,y1+1):
                for xx in range(x,x+tw):
                    if x0<=xx<=x1 and inside(xx,yy): c.p(xx,yy,col)
            for yy in range(top+3,y1-1,3):
                for xx in range(x+1,x+tw-1,2):
                    if rnd.random()<(0.18 if row==0 else 0.28) and x0<=xx<=x1 and inside(xx,yy):
                        on=(rnd.random()<0.85) or (f//4)%2
                        if on: c.p(xx,yy,'lit0' if rnd.random()<0.8 else 'lit2')
            if row==1 and rnd.random()<0.3 and inside(x+1,top+2):
                for xx in range(x+1,min(x1,x+tw-1)):
                    if inside(xx,top+2): c.p(xx,top+2,'lit1')
            x+=tw+rnd.randint(0,3)
    # a ship crossing
    sx=x0+((f*2+seed*7)%(x1-x0+20))-10; sy=y0+int((y1-y0)*0.55)
    for dx,col in ((0,'m3'),(1,'m3'),(2,'m4'),(3,'m3'),(-1,'m2'),(-2,'lit2')):
        if x0<=sx+dx<=x1 and inside(sx+dx,sy): c.p(sx+dx,sy,col)
    if inside(sx+1,sy-1) and x0<=sx+1<=x1: c.p(sx+1,sy-1,'m2')

def porthole(c,cx,cy,r,f=0):
    city(c,int(cx-r),int(cy-r),int(cx+r),int(cy+r),f,seed=5,inside=lambda x,y:math.hypot(x-cx,y-cy)<=r-7)
    c.ring(cx,cy,r-7,r-5,'m0'); c.ring(cx,cy,r-5,r,'m2'); c.ring(cx,cy,r-1,r,'m1')
    c.ring(cx,cy,r-5,r-4,'m3',lambda x,y:y<cy-r*0.3 and x<cx)
    for a in range(0,360,30):
        bx=cx+math.cos(math.radians(a))*(r-2.5); by=cy+math.sin(math.radians(a))*(r-2.5)
        c.p(int(bx),int(by),'m4'); c.p(int(bx),int(by)+1,'m0')
    # glass glint
    for i in range(6): c.p(int(cx-r*0.45)+i,int(cy-r*0.55)+i,'sky4')

def notes(c,x,y):
    c.r(x,y,x+22,y+24,'tan2'); c.r(x+2,y+2,x+20,y+16,'sky2'); c.r(x+2,y+11,x+20,y+16,'city1')
    for xx in range(x+4,x+18,3): c.vl(xx,y+8+(xx%5),y+15,'city0')
    c.r(x+9,y-2,x+13,y+1,'br1'); c.hl(x+1,x+22,y+25,'shadow')
    y2=y+32
    c.r(x+1,y2,x+23,y2+28,'tan1'); c.hl(x+1,x+23,y2,'tan2'); c.r(x+10,y2-2,x+13,y2+1,'mar3')
    for i in range(3):
        yy=y2+6+i*7; c.r(x+4,yy,x+8,yy+4,'tan0'); c.r(x+5,yy+1,x+7,yy+3,'tan1')
        c.p(x+5,yy+2,'mar4'); c.p(x+6,yy+3,'mar4'); c.p(x+7,yy+1,'mar4'); c.p(x+8,yy,'mar4')
        c.hl(x+11,x+20,yy+2,'tan0')
    c.hl(x+2,x+24,y2+29,'shadow')

def wall_box(c,x,y,f=0):
    c.r(x,y,x+16,y+52,'m1'); c.vl(x,y,y+52,'m2'); c.r(x+3,y+4,x+13,y+48,'m0')
    for i in range(4):
        on=((f//2+i)%5)!=0
        c.r(x+6,y+8+i*10,x+10,y+12+i*10,'amber' if on else 'br0')
        if on: c.hl(x+7,x+9,y+9+i*10,'bulb1')
    c.hl(x,x+16,y+53,'shadow')

def plant(c,x,y,seed=9):
    rnd=random.Random(seed)
    c.r(x+4,y+30,x+24,y+52,'m2'); c.r(x+3,y+28,x+25,y+31,'m3'); c.vl(x+4,y+31,y+52,'m3'); c.vl(x+24,y+31,y+52,'m1')
    c.r(x+9,y+38,x+19,y+45,'tan1'); c.hl(x+11,x+17,y+40,'tan0'); c.hl(x+11,x+16,y+42,'tan0')
    for i in range(7):             # leaves: teardrops fanning out
        a=math.radians(-160+i*24); L=rnd.randint(12,18)
        bx,by=x+14,y+28
        for s in range(L):
            px_=bx+math.cos(a)*s; py_=by+math.sin(a)*s*0.9
            wdt=max(0,int(math.sin(s/L*math.pi)*3))
            for k in range(-wdt,wdt+1):
                c.p(int(px_-math.sin(a)*k),int(py_+math.cos(a)*k),'g3' if k<0 else 'g2')
        c.p(int(bx+math.cos(a)*(L-1)),int(by+math.sin(a)*(L-1)*0.9),'g4')

def mug(c,x,y,f=0,steam=True):
    c.r(x,y,x+13,y+16,'tan2'); c.vl(x,y,y+16,'tan1'); c.vl(x+13,y,y+16,'tan0'); c.hl(x,x+13,y,'cream')
    c.r(x+1,y+1,x+12,y+2,'wd1')
    c.ring(x+16,y+8,3,5,'tan1',lambda xx,yy:xx>x+13);
    c.ring(x+7,y+9,3,4,'mar3'); c.hl(x+2,x+12,y+9,'mar4')
    c.hl(x-1,x+15,y+17,'shadow')
    if steam:
        for k in range(3):
            ph=(f*2+k*8)%24
            for j in range(5):
                yy=y-3-ph-j; xx=x+4+k*3+int(round(math.sin((yy+k*3)*0.35)*1.5))
                if yy>y-24: c.p(xx,yy,'steam1' if j<2 and ph<14 else 'steam0')

def notebook(c,x,y):
    for i in range(14):
        c.hl(x+i//3,x+28+i//3,y+i,'cream'); c.hl(x+30+i//3,x+58+i//3,y+i,'tan2')
    c.vl(x+29,y,y+13,'tan0'); c.vl(x+30,y,y+13,'tan0')
    for i in range(3):
        c.hl(x+5+i,x+24,y+3+i*4,'tan0'); c.hl(x+35+i,x+54,y+3+i*4,'tan0')
        c.r(x+4,y+2+i*4,x+5,y+3+i*4,'mar3')
    c.hl(x+1,x+63,y+14,'mar1'); c.hl(x+2,x+64,y+15,'shadow')
    for i in range(18):            # pen
        c.p(x+40+i,y+12-i//3,'mar4' if i<12 else 'br2'); c.p(x+40+i,y+13-i//3,'mar2')
    c.p(x+58,y+6,'m4')

def desk(c,y,top_h=9):
    c.r(0,y,c.w-1,y+top_h,'wd3'); c.hl(0,c.w-1,y,'wd4'); c.hl(0,c.w-1,y+top_h,'wd1')
    for x in range(7,c.w,23): c.vl(x,y+2,y+top_h-2,'wd2')
    c.r(0,y+top_h+1,c.w-1,c.h-1,'wd1')
    for x in range(0,c.w,73):
        c.r(x+4,y+top_h+8,x+66,c.h-4,'wd2'); c.hl(x+4,x+66,y+top_h+8,'wd0'); c.r(x+30,y+top_h+14,x+40,y+top_h+15,'br1')

def chair(c,x,y):
    R=10
    for yy in range(y,c.h):
        dy=yy-y
        inset=R-int(math.sqrt(max(0,R*R-(R-dy)**2))) if dy<R else 0
        for xx in range(x+inset,c.w):
            col='mar2'
            if xx==x+inset or dy==0: col='mar1'
            elif dy<3 or xx<x+inset+3: col='mar3'
            c.p(xx,yy,col)
    for i,yy in enumerate(range(y+16,c.h-4,18)):      # tufted cushion rows
        for xx in range(x+10+(i%2)*10,c.w,20):
            c.p(xx,yy,'mar0'); c.p(xx+1,yy,'mar1'); c.p(xx,yy+1,'mar4')
        c.hl(x+6,c.w-1,yy+8,'mar1')
    c.r(x+44,y+6,x+70,c.h-1,'m2'); c.vl(x+44,y+6,c.h-1,'m3'); c.hl(x+44,x+70,y+6,'m3')   # folded blanket
    for yy in range(y+12,c.h,8): c.hl(x+45,x+70,yy,'m1'); c.hl(x+45,x+70,yy+1,'mar3')
    c.vl(x+71,y+6,c.h-1,'mar0')

def step_sign(c,cx,y,cur,count='',f=0,hang=True):
    steps=[('1','문답'),('2','등록부'),('3','출항')]
    labels=[f'{n} {s}' for n,s in steps]
    if count: labels[0]=f'1 문답 {count}'
    ws=[c.tw(l,'f11')+8 for l in labels]
    inner=sum(ws)+9*2; x0=cx-inner//2-6; x1=cx+inner//2+6; y1=y+31
    if hang:
        for hx_ in (x0+14,x1-14):
            for yy in range(12,y): c.p(hx_,yy,'m2' if yy%3 else 'm3')
    c.r(x0,y,x1,y1,'mar0'); c.r(x0+1,y+1,x1-1,y1-1,'mar1'); c.hl(x0+1,x1-1,y+1,'mar2')
    c.hl(x0+1,x1-1,y1,'shadow')
    for bx,by in ((x0+2,y+2),(x1-3,y+2),(x0+2,y1-3),(x1-3,y1-3)): c.p(bx,by,'m4'); c.p(bx+1,by+1,'m1')
    c.t(cx,y+4,'INTAKE · 선장 등록','f7','tan0',anchor='ma')
    x=x0+6; py=y+14
    for i,(l,w) in enumerate(zip(labels,ws)):
        if i==cur:
            blink=(f//3)%4!=3
            c.r(x,py,x+w-1,py+13,'amber' if blink else 'br2'); c.hl(x,x+w-1,py,'bulb1'); c.hl(x,x+w-1,py+13,'br0')
            c.t(x+4,py+1,l,'f11','amberbg')
        elif i<cur:
            c.r(x,py,x+w-1,py+13,'mar2'); c.t(x+4,py+1,l,'f11','mar4')
        else:
            c.r(x,py,x+w-1,py+13,'mar0'); c.hl(x,x+w-1,py,'mar1'); c.t(x+4,py+1,l,'f11','mar3')
        x+=w
        if i<2:
            c.t(x+2,py+1,'›','f11','tan0' if i<cur else 'mar3'); x+=9
    return x0,x1

# ---------- UI paste ----------
CAPS={n:Image.open(CAP+f'phone-390x844-dpr3-ko-{n}.png').convert('RGB') for n in ('question','record')}
def wall_colors(cap):
    nat=cap.crop((2,2,1170,2532)).resize((292,633),Image.NEAREST)
    return set(nat.crop((0,545,292,633)).getdata())|set(nat.crop((0,40,292,100)).getdata())
WALL={n:wall_colors(cap) for n,cap in CAPS.items()}
def paste_ui(big,name,rect,dy=0,dx=0,keyed=False):
    x0,y0,x1,y1=rect
    src=CAPS[name].crop((x0*K,y0*K,x1*K,y1*K))
    if keyed:   # drop the old wall around the paper (rings and shadow stay)
        m=Image.new('L',src.size,255); mp=m.load(); sp=src.load()
        for y in range(0,src.size[1],K):
            for x in range(0,src.size[0],K):
                if sp[x+2,y+2] in WALL[name]:
                    for yy in range(y,min(y+K,src.size[1])):
                        for xx in range(x,min(x+K,src.size[0])): mp[xx,yy]=0
        big.paste(src,((x0+dx)*K,(y0+dy)*K),m)
    else: big.paste(src,((x0+dx)*K,(y0+dy)*K))

Q_UI=[(34,116,123,143),(206,120,259,140),(36,148,257,312),(34,318,258,372),(34,379,258,404),(34,408,258,433),(34,437,258,462),(34,466,258,491),(34,498,258,526)]
Q_TEXT=Q_UI[3:]
R_PAPER=(24,104,264,512); R_BTN=(30,509,258,540)

# ---------- scenes ----------
def room_P(f,cur,count=''):
    c=C(); wall(c)
    glow(c,20,92,96,1.25); glow(c,276,600,70,0.6); glow(c,23,560,40,0.35)
    pipe(c); ivy(c,40,10,46,1); ivy(c,52,10,30,2); ivy(c,250,10,22,4)
    lamp(c,20,12,84,f)
    screen_small(c,236,62,48,34,f)
    porthole(c,302,232,54,f)
    notes(c,5,166)
    wall_box(c,8,372,f)
    plant(c,262,400)
    step_sign(c,146,22,cur,count,f)
    desk(c,566); chair(c,206,544)
    mug(c,18,546,f); notebook(c,74,552); lantern(c,150,534,f); glow(c,157,548,36,0.7)
    return c

def holo_beam(c,cx,top,base,half_top,half_base,f):
    for y in range(top,base):
        t=(y-top)/(base-top); hw=half_top+(half_base-half_top)*t
        for x in range(int(cx-hw),int(cx+hw)+1):
            e=abs(x-cx)/max(1,hw)
            v=(0.35+0.4*(1-e))*(0.6+0.4*t)+BAYER[y%4][x%4]/16.0*0.5
            if v>0.62: c.px[x,y]=mix(c.px[x,y],P['h3'],0.18 if v<0.85 else 0.3)

def holo_frame(c,x0,y0,x1,y1,f):
    scan=(f*5)%(y1-y0)
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            k=0.12 if y%2==0 else 0.06
            if abs(y-y0-scan)<2: k=0.28
            c.px[x,y]=mix(c.px[x,y],P['h2'],k)
    for (a,b) in ((x0,y0),(x1-5,y0),(x0,y1),(x1-5,y1)): c.hl(a,a+5,b,'h3')
    for (a,b) in ((x0,y0),(x1,y0),(x0,y1-5),(x1,y1-5)): c.vl(a,b,b+5,'h3')

def holo_ship(c,cx,cy,f):
    # the DEV-019 distress ship, redrawn as a hologram outline
    pts=[(-30,0),(-14,-2),(-2,-4),(4,-12),(6,-4),(14,-2),(18,0),(14,2),(6,4),(4,12),(-2,4),(-14,2)]
    for i in range(len(pts)):
        (ax,ay),(bx,by)=pts[i],pts[(i+1)%len(pts)]
        n=max(abs(bx-ax),abs(by-ay))
        for s in range(n+1):
            c.p(int(round(cx+ax+(bx-ax)*s/n)),int(round(cy+ay+(by-ay)*s/n)),'h4')
    for x in range(-26,14,3): c.p(cx+x,cy,'h3')
    on=(f//2)%3!=2
    c.disc(cx+23,cy,3,3,'red' if on else 'mar3'); c.p(cx+23,cy,'bulb2' if on else 'mar4')
    for (a,b) in ((18,-6),(28,-6),(18,6),(28,6)):
        c.hl(cx+a,cx+a+1,cy+b,'h3')
    for ax,ay,r in ((-38,-22,4),(34,-28,3),(-24,24,3)):
        c.ring(cx+ax,cy+ay,r-1,r,'h3')
    c.ring(cx+70,cy+70,48,49,'h3',lambda x,y:y<cy+40 and x>cx+20)

ICONS={  # 9x9 job glyphs (pilot, scout, vanguard, engineer, medic, envoy)
 'pilot':["....#....","...###...","..#####..","....#....","#########",".#..#..#.","....#....","...#.#...","..#...#.."],
 'scout':[".........","..#####..",".#.....#.","#..###..#","#..#.#..#","#..###..#",".#.....#.","..#####..","........."],
 'vanguard':["#########","#.......#","#.......#","#...#...#","#..###..#",".#..#..#.","..#...#..","...#.#...","....#...."],
 'engineer':[".##...##.","#.#...#.#","#.#...#.#",".###.###.","..#####..","...###...","...###...","...###...","...###..."],
 'medic':["...###...","...#.#...","...#.#...","####.####","#.......#","####.####","...#.#...","...#.#...","...###..."],
 'envoy':[".#######.","#.......#","#.#.#.#.#","#.......#",".#######.","..#......",".#.......","#........","........."]}
def icon(c,x,y,name,col,bg=None):
    if bg: c.r(x-2,y-2,x+10,y+10,bg)
    for j,row in enumerate(ICONS[name]):
        for i,ch in enumerate(row):
            if ch=='#': c.p(x+i,y+j,col)

def silhouette(c,x,y,f):
    # featureless seated-figure placeholder (not a character design; CHAR gates apply to any real figure)
    c.disc(x+30,y+20,13,14,'shadow')
    c.disc(x+26,y+62,34,30,'shadow',lambda xx,yy:yy<=y+92)
    c.r(x-6,y+70,x+60,y+92,'shadow')
    c.r(x+40,y+66,x+78,y+80,'shadow'); c.disc(x+80,y+73,6,7,'shadow')
    for yy in range(y+8,y+30): c.p(x+42 if yy<y+20 else x+43,yy,'br1')     # rim light from the lamp
    c.hl(x+44,x+82,y+65,'br0')

def lantern(c,x,y,f):
    c.r(x+2,y,x+12,y+2,'m1'); c.vl(x+7,y-4,y,'m2')
    c.r(x,y+3,x+14,y+26,'m0'); c.r(x+2,y+5,x+12,y+24,'bulb0'); c.r(x+4,y+8,x+10,y+21,'bulb1')
    if f%12!=5: c.r(x+6,y+12,x+8,y+18,'bulb2')
    for xx in (x+1,x+7,x+13): c.vl(xx,y+3,y+26,'m1')
    c.r(x-1,y+27,x+15,y+29,'m1')

def projector(c,cx,y):
    c.disc(cx,y,30,5,'m0'); c.disc(cx,y-1,28,4,'m1'); c.disc(cx,y-2,18,2.5,'h1'); c.disc(cx,y-2,10,1.5,'h3')

def back_L(c,f,win=(140,36,284,232)):
    wall(c)
    for y in range(c.h):           # cooler, darker back room
        for x in range(c.w): c.px[x,y]=mix(c.px[x,y],P['sky1'],0.25)
    x0,y0,x1,y1=win
    city(c,x0,y0,x1,y1,f,seed=11)
    c.r(x0-4,y0-4,x1+4,y0-1,'m1'); c.r(x0-4,y1+1,x1+4,y1+5,'m1'); c.r(x0-4,y0,x0-1,y1,'m1'); c.r(x1+1,y0,x1+4,y1,'m1')
    c.hl(x0-4,x1+4,y0-4,'m2'); c.r((x0+x1)//2-1,y0,(x0+x1)//2+1,y1,'m1'); c.r(x0,(y0+y1)//2+20,x1,(y0+y1)//2+21,'m1')
    glow(c,112,86,120,1.35)

def scene_LQ(f):
    c=C(); back_L(c,f)
    pipe(c); ivy(c,10,10,60,7); ivy(c,26,10,40,8)
    lamp(c,112,12,74,f)
    c.r(16,44,40,122,'mar2'); c.vl(16,44,122,'mar3'); c.r(16,122,28,128,'mar2'); c.r(29,122,40,128,'mar2')
    for i in range(5): c.p(28,70+i,'tan1'); c.p(26+i,72,'tan1')
    c.ring(28,72,7,8,'tan0',lambda x,y:y>74 or y<70)
    holo_beam(c,146,150,300,70,24,f)
    holo_frame(c,78,136,214,250,f)
    holo_ship(c,150,192,f)
    step_sign(c,146,18,0,'1/5',f)
    desk(c,300,10)
    for y in range(311,c.h):      # the desk front sits in shadow under the UI
        for x in range(c.w): c.px[x,y]=mix(c.px[x,y],P['shadow'],0.55)
    glow(c,253,300,40,0.8)
    projector(c,146,300)
    silhouette(c,4,214,f)
    mug(c,92,284,f); lantern(c,246,272,f)
    return c

def scene_LR(f,dy=92):
    c=C(); back_L(c,f,win=(150,34,286,180))
    pipe(c); ivy(c,10,10,48,7)
    lamp(c,40,12,52,f)
    holo_beam(c,146,40,196,44,30,f)
    holo_frame(c,62,38,230,188,f)
    # bust placeholder + orbiting job glyphs (main/support lit)
    c.disc(146,96,12,13,'h1'); c.disc(146,138,30,22,'h1',lambda x,y:y<=154); c.ring(146,96,11,12,'h3')
    order=['pilot','scout','vanguard','engineer','medic','envoy']
    for i,n in enumerate(order):
        a=math.radians(i*60+f*5-90)
        x=int(146+math.cos(a)*68)-4; y=int(116+math.sin(a)*34)-4
        col='amber' if n=='envoy' else ('bulb1' if n=='vanguard' else 'h3')
        icon(c,x,y,n,col,bg='amberbg' if n in('envoy','vanguard') else 'h0')
    step_sign(c,146,16,1,'',f)
    desk(c,190,8)
    projector(c,146,192)
    return c

# ---------- render ----------
def compose(c,ui):
    big=c.im.resize((W*K,H*K),Image.NEAREST)
    for args in ui: paste_ui(big,*args)
    return big

def P_question(f): return compose(room_P(f,0),[('question',r) for r in Q_UI])
def P_record(f): return compose(room_P(f,1),[('record',R_PAPER,0,0,True),('record',R_BTN,0,0,True)])
def L_question(f): return compose(scene_LQ(f),[('question',r) for r in Q_TEXT])
def L_record(f,dy=92): return compose(scene_LR(f),[('record',R_PAPER,dy,0,True),('record',R_BTN,dy,0,True)])

if __name__=='__main__':
    for name,fn in (('P-question',P_question),('P-record',P_record),('L-question',L_question),('L-record',L_record)):
        fn(0).save(OUT+name+'.png'); print(name)
        if os.environ.get('ANIM'):
            frames=[fn(i).reduce(2) for i in range(12)]
            frames[0].save(OUT+name+'-anim.webp',save_all=True,append_images=frames[1:],duration=125,loop=0,lossless=True)
            print(name,'anim')
