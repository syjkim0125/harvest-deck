# DEV-021 text density mocks: the same question block on a 390x844 DPR3 phone (1170 physical px wide).
# A: Galmuri at k=4 (as built), B: Galmuri at k=3, C: pixel frames + smooth Noto Sans KR body text.
# GALMURI_DIR=<galmuri@2.40.3 dist/> NOTO=<NotoSansKR-Medium.ttf from game/tools/prepare_opening_font.py> OUT_DIR=. python3 mock.py
from PIL import Image, ImageDraw, ImageFont
import os
G=os.environ.get('GALMURI_DIR','./galmuri/dist/').rstrip('/')+'/'
NOTO=os.environ.get('NOTO','../../../../../game/art/opening/NotoSansKR-Medium.ttf')
OUT=os.environ.get('OUT_DIR','.').rstrip('/')+'/'
C=dict(wall1='#2c3438',wall2='#3d4a4c',seam='#171a1e',panel='#25272d',pline='#5a5f66',plite='#7d838a',title='#31343b',ink='#d7dcdc',mute='#8d9496',
 tealb='#8fe3cf',well='#16181c',amber='#f2b45a',amberbg='#2e1d12')
Q='소행성대 깊은 곳에서 구조 신호가 깜빡인다. 연료는 왕복 한 번 분량.'
OPTS=['바로 들어간다. 길은 내가 낸다','드론을 먼저 띄워 정체를 확인한다','의료 키트를 챙긴다. 누가 다쳤을 수 있다','통신부터 건다. 신호 주인이 누구지?']
PW=1170
def gal(name,size): return ImageFont.truetype(G+name,size)
def render(k, body, out, sel=1):
    nw=PW//k
    f11=gal('Galmuri11.ttf',12); f9=gal('Galmuri9.ttf',10)
    if body=='pixel':
        bf=f11; meas=lambda s: bf.getlength(s); lh=14
    else:
        # smooth body text drawn at physical resolution; size in phys px
        sz=int(round(13.5*3)); bf=ImageFont.truetype(NOTO,sz); meas=lambda s: bf.getlength(s)/k; lh=int(round(sz*1.35/k))
    def wrap(s,w):
        out,line=[],''
        for ch in s:
            if meas(line+ch)>w and line:
                if ' ' in line: i=line.rfind(' '); out.append(line[:i]); line=line[i+1:]+ch
                else: out.append(line); line=ch
            else: line+=ch
        out.append(line); return out
    # layout (native px)
    m=6; ww=nw-2*m; y=4
    ql=wrap(Q,ww-12)
    dh=15+6+len(ql)*lh+4
    rows=[]
    for o in OPTS:
        ls=wrap(o,ww-30); rows.append(ls)
    rh=[max(22,len(ls)*lh+8) for ls in rows]
    H=y+dh+6+sum(rh)+5*len(rh)+16
    im=Image.new('RGB',(nw,H),C['wall1']); d=ImageDraw.Draw(im); d.fontmode='1'
    for x in range(0,nw,40): d.line([x+39,0,x+39,H],fill=C['seam']); d.line([x,0,x,H],fill=C['wall2'])
    texts=[]  # (x,y,s,color) in native coords for smooth pass
    def T(x,yy,s,c='ink',f=None):
        if body=='pixel' or f is not None: d.text((x,yy),s,font=f or bf,fill=C[c])
        else: texts.append((x,yy,s,c))
    # window
    d.rectangle([m,y,m+ww-1,y+dh-1],fill=C['panel'],outline=C['pline']); d.line([m+1,y+1,m+ww-2,y+1],fill=C['plite'])
    d.rectangle([m+1,y+1,m+ww-2,y+13],fill=C['title']); d.line([m+1,y+14,m+ww-2,y+14],fill=C['pline'])
    d.text((m+ww//2,y+8),'수신: 조난 신호',font=f9,fill=C['ink'],anchor='mm')
    yy=y+19
    for l in ql: T(m+6,yy,l); yy+=lh
    y+=dh+6
    for i,ls in enumerate(rows):
        h=rh[i]; s=(i==sel)
        d.rectangle([m,y,m+ww-1,y+h-1],fill=C['amberbg'] if s else C['panel'],outline=C['amber'] if s else C['pline'])
        ky=y+h//2-6
        d.rectangle([m+4,ky,m+16,ky+12],fill=C['well'],outline=C['plite'])
        d.text((m+10,ky+6),'ABCD'[i],font=f9,fill=C['tealb'],anchor='mm')
        ty=y+(h-len(ls)*lh)//2+(0 if body=='pixel' else 0)
        for l in ls: T(m+22,ty,l,'amber' if s else 'ink'); ty+=lh
        y+=h+5
    d.text((nw//2,y+4),'한 번 더 누르면 확정',font=f9,fill=C['mute'],anchor='ma')
    big=im.resize((nw*k,H*k),Image.NEAREST)
    if body!='pixel':
        D=ImageDraw.Draw(big)
        for (x,yy,s,c) in texts: D.text((x*k,yy*k+int(lh*k*0.08)),s,font=bf,fill=C[c])
    canvas=Image.new('RGB',(PW,big.height),'#1f2328'); canvas.paste(big,(0,0))
    canvas.save(OUT+out); print(out,'k',k,'native',nw,'x',H)
render(4,'pixel','A-current-k4.png')
render(3,'pixel','B-dense-k3.png')
render(4,'smooth','C-mixed-k4.png')
