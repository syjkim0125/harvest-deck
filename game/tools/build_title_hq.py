"""Build exact-pixel lossless responsive title derivatives, outside the Godot PCK."""
import argparse, hashlib, io, json, pathlib
from PIL import Image, ImageFilter, ImageOps, __version__ as PIL_VERSION

MASTER_SHA = '79666dbe1647b519dcd10059b2070892529babdc1b20e8f2fed59cd0f5b122d0'
PNG_SHA = '7edc948ea76515f9ed68799cab72e1d41545d7c51550d9d87ec0878c7651ed50'
SOURCE_ID = 'f2655e10-bba6-42fd-90d1-4441ccc7dd33'

def sha(data): return hashlib.sha256(data).hexdigest()
def landscape(src, size):
    return src.resize(size, Image.Resampling.LANCZOS).filter(ImageFilter.UnsharpMask(radius=0.85, percent=35, threshold=4))
def portrait(src, size):
    w,h=size
    extended=ImageOps.fit(src, size, Image.Resampling.LANCZOS, centering=(0.5,0.5)).filter(ImageFilter.GaussianBlur(w/23))
    extended=Image.blend(extended,Image.new('RGB',size,(17,21,39)),0.74)
    hero=landscape(src,(w,round(w*src.height/src.width)))
    y=round(h*0.365-hero.height/2)
    mask=Image.new('L', hero.size,255)
    fade=max(1,round(hero.height*0.105))
    for k in range(fade):
        a=round(255*k/fade)
        mask.paste(a,(0,k,w,k+1)); mask.paste(a,(0,hero.height-k-1,w,hero.height-k))
    extended.paste(hero,(0,y),mask)
    return extended

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--source',type=pathlib.Path,required=True)
    ap.add_argument('--out',type=pathlib.Path,required=True)
    args=ap.parse_args()
    raw=args.source.read_bytes(); assert sha(raw)==MASTER_SHA,'approved master hash mismatch'
    src=Image.open(args.source).convert('RGB'); assert src.size==(1672,941)
    args.out.mkdir(parents=True,exist_ok=True)
    result={'version':1,'source_id':SOURCE_ID,'source_sha256':MASTER_SHA,'original_png_sha256':PNG_SHA,'source_dimensions':list(src.size),'method':'Lanczos + mild UnsharpMask(radius=.85,percent=35,threshold=4); portrait blurred/tinted extension; no AI detail reconstruction','pillow':PIL_VERSION,'tiers':[]}
    for orient,sizes in [('landscape',[(1920,1080),(2560,1440),(3840,2160)]),('portrait',[(1080,1920),(1440,2560)])]:
        for w,h in sizes:
            im=landscape(src,(w,h)) if orient=='landscape' else portrait(src,(w,h))
            temp=args.out/'temp.webp'; im.save(temp,lossless=True,method=6)
            data=temp.read_bytes()
            assert data[:4]==b'RIFF' and data[8:12]==b'WEBP' and data[12:16]==b'VP8L'
            decoded=Image.open(temp).convert('RGB')
            assert decoded.size==im.size and decoded.tobytes()==im.tobytes()
            png=io.BytesIO(); im.save(png,format='PNG',compress_level=9)
            assert Image.open(png).convert('RGB').tobytes()==im.tobytes()
            digest=sha(data); filename=f'wallpaper03-{orient}-{w}x{h}-{digest[:12]}.webp'
            temp.rename(args.out/filename)
            result['tiers'].append({'orientation':orient,'width':w,'height':h,'file':filename,'bytes':len(data),'png_comparison_bytes':png.tell(),'sha256':digest,'format':'webp','lossless':True,'color_space':'sRGB','import_policy':'runtime ImageTexture; no GPU lossy compression','decoded_sha256':sha(im.tobytes())})
            print(filename,len(data),flush=True)
    (args.out/'manifest.json').write_text(json.dumps(result,indent=2)+'\n')
if __name__=='__main__': main()
