# L preview from the user's reference 3 and 4, at the user's request (2026-12-08: "저 이미지 2개 그대로 픽셀화해서
# 적용시켜봐 저 캐릭터들 그대로 하고, 이미지 배치들 그대로").
# AUTOMATIC DOWNSAMPLING: an area-average shrink plus a fixed 48-colour palette, no hand placement.
# This is a layout and mood preview only. Under PIXEL-ART-01 it is not a new original and not a game asset: an adopted
# picture is redrawn as code-native pixels, and its characters go through the CHAR gates.
# REF_DIR=refs CAP_DIR=../dev-021/impl FONT_DIR=../../../../game/art/font-pixel OUT_DIR=. python3 pixelize_l.py
from PIL import Image
import os, importlib.util
REF=os.environ.get('REF_DIR','refs').rstrip('/')+'/'
OUT=os.environ.get('OUT_DIR','.').rstrip('/')+'/'
spec=importlib.util.spec_from_file_location('mock',os.path.join(os.path.dirname(os.path.abspath(__file__)),'mock.py'))
M=importlib.util.module_from_spec(spec); spec.loader.exec_module(M)
W,H,K=M.W,M.H,M.K
COLORS=48

def pixelize(path,w):
    im=Image.open(path).convert('RGB')
    h=round(im.height*w/im.width)
    small=im.resize((w,h),Image.BOX)
    return small.quantize(COLORS,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert('RGB')

def base(f=0):
    c=M.C(); M.wall(c)
    M.desk(c,600,8)
    return c

def animate_band(band,f):
    # motion on top of the shrunk picture: hologram scan line and flicker, warm lights breathing, window lights blinking
    b=band.copy(); px=b.load(); w,h=b.size
    scan=(f*6)%h; warm=(0,6,10,6,0,-4,-8,-4,0,4,8,4)[f%12]
    import random
    rnd=random.Random(f//3)
    for y in range(h):
        for x in range(w):
            r,g,bl=px[x,y]
            if bl>r+25 and g>r and bl>90:                      # cyan hologram light
                k=40 if abs(y-scan)<2 else (-12 if f%12==7 else 0)
                px[x,y]=(max(0,min(255,r+k//2)),max(0,min(255,g+k)),max(0,min(255,bl+k)))
            elif r>200 and g>130 and bl<140:                     # lamp and lantern light
                px[x,y]=(min(255,r+warm),max(0,min(255,g+warm)),bl)
            elif r>170 and g>140 and bl<120 and y<h*0.75 and rnd.random()<0.06:
                px[x,y]=(r//2,g//2,bl//2)                          # a window light goes off for a moment
    return b

def band_screen(ref,ui,shift,f=0):
    c=base(f)
    band=animate_band(pixelize(REF+ref,W),f) if f else pixelize(REF+ref,W)
    c.im.paste(band,(0,0))
    c.r(0,band.height,W-1,band.height+1,'shadow')
    big=c.im.resize((W*K,H*K),Image.NEAREST)
    for args in ui: M.paste_ui(big,*args)
    return big,band.height

if __name__=='__main__':
    # portrait phone 390x844 (k=4): the landscape picture can only take the full width -> a top band 292 px wide
    q_ui=[('question',r,52) for r in M.Q_UI]
    img,bh=band_screen('ref3.png',q_ui,52); img.save(OUT+'L2-question-k4.png'); img.reduce(2).save(OUT+'L2-question.png')
    r_ui=[('record',M.R_PAPER,60,0,True),('record',M.R_BTN,60,0,True)]
    img,bh=band_screen('ref4.png',r_ui,60); img.save(OUT+'L2-record-k4.png'); img.reduce(2).save(OUT+'L2-record.png')
    if os.environ.get('ANIM'):
        for name,ref,ui,sh in (('question','ref3.png',q_ui,52),('record','ref4.png',r_ui,60)):
            frames=[band_screen(ref,ui,sh,i)[0].reduce(2) for i in range(12)]
            frames[0].save(OUT+f'L2-{name}-anim.webp',save_all=True,append_images=frames[1:],duration=125,loop=0,lossless=True)
    # the same pictures at their own density (about 4 screen px per art pixel), as on a landscape screen
    for n in ('ref3','ref4'):
        p=pixelize(REF+n+'.png',418); p.save(OUT+f'L2-{n}-native418.png')
        p.resize((p.width*K,p.height*K),Image.NEAREST).reduce(2).save(OUT+f'L2-{n}-wide.png')
        print(n,'band',W,'x',round(941*W/1672),'wide',p.size)
