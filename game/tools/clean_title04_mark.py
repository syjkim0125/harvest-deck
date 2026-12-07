"""Title 04: remove the generator's visible corner mark from both source plates.

The mark is a white four-point star blended at ~50% opacity. Its alpha is measured on
the portrait plate (flat dark background under the mark), then the blend is reversed
on each plate: original = (shown - alpha*255) / (1 - alpha). Only a 1-2 px rim is
inpainted. Inputs stay in the repository unchanged; outputs are the *-clean.webp plates.
Requires: pip install opencv-python-headless pillow numpy (not needed in CI).
"""
from pathlib import Path
import hashlib
import cv2, numpy as np
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]/'art-source'
R=70
PLATES={'portrait':dict(sha='be3f9d0657cbd6ef632c7170153c878bdb244f4d5103bcbb9e7eccc20100c5b8',center=(1423,2640)),
        'landscape':dict(sha='1c4b6ea099b2854070442479850afe3fbc6d548404131762048adef762508741',center=(2639,1424))}
def load(name,sha):
    raw=(ROOT/f'title04-{name}-source.webp').read_bytes()
    assert hashlib.sha256(raw).hexdigest()==sha,name
    return np.array(Image.open(ROOT/f'title04-{name}-source.webp').convert('RGB')).astype(np.float32)
def roi(img,c): x,y=c; return img[y-R:y+R,x-R:x+R]
portrait=load('portrait',PLATES['portrait']['sha'])
pr=roi(portrait,PLATES['portrait']['center'])
yy,xx=np.mgrid[-R:R,-R:R]
bg=np.median(pr[np.hypot(yy,xx)>R-8],axis=0)
alpha=((pr-bg)/(255.0-bg)).mean(axis=2)
core=(alpha>0.15).astype(np.uint8)
_,lab=cv2.connectedComponents(core); core=(lab==lab[R,R]).astype(np.uint8)
alpha=np.clip(alpha,0,0.9)*cv2.dilate(core,np.ones((5,5),np.uint8))
rim=((alpha>0.01)&(alpha<0.2)).astype(np.uint8)
for name,spec in PLATES.items():
    img=portrait if name=='portrait' else load(name,spec['sha'])
    a=alpha[...,None]
    rec=np.clip((roi(img,spec['center'])-a*255.0)/(1.0-a),0,255)
    rec=cv2.inpaint(rec.astype(np.uint8),rim,3,cv2.INPAINT_TELEA)
    out=img.copy(); x,y=spec['center']; out[y-R:y+R,x-R:x+R]=rec
    path=ROOT/f'title04-{name}-clean.webp'
    Image.fromarray(out.astype(np.uint8)).save(path,format='WEBP',lossless=True,method=4)
    print(path.name,hashlib.sha256(path.read_bytes()).hexdigest())
