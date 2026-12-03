"""Reproducible title derivatives; run after web export, never pack HQ into PCK."""
from pathlib import Path
from PIL import Image, ImageFilter
import hashlib, json, io
ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'art-source/title03-source.webp'
OUT=ROOT/'build/web/title-hq'
SOURCE_SHA='79666dbe1647b519dcd10059b2070892529babdc1b20e8f2fed59cd0f5b122d0'
def sha(b): return hashlib.sha256(b).hexdigest()
assert sha(SOURCE.read_bytes())==SOURCE_SHA
src=Image.open(SOURCE).convert('RGB')
assert src.size==(1672,941)
OUT.mkdir(parents=True,exist_ok=True)
records=[]
for orientation,sizes in [('landscape',[(1920,1080),(2560,1440),(3840,2160)]),('portrait',[(1080,1920),(1440,2560)])]:
    for w,h in sizes:
        if orientation=='landscape':
            im=src.resize((w,h),Image.Resampling.LANCZOS).filter(ImageFilter.UnsharpMask(radius=0.7,percent=35,threshold=3))
        else:
            # Preserve the complete original artwork and wordmark. Extend with soft
            # source-colored sky/ground rather than crop the logo or traveler.
            scale=max(w/src.width,h/src.height)
            bg=src.resize((round(src.width*scale),round(src.height*scale)),Image.Resampling.LANCZOS)
            left=(bg.width-w)//2; top=(bg.height-h)//2
            im=bg.crop((left,top,left+w,top+h)).filter(ImageFilter.GaussianBlur(w/24))
            fg=src.resize((w,round(w*src.height/src.width)),Image.Resampling.LANCZOS)
            y=round(h*.20)
            # Only blend narrow outside edges, keep logo/scene interior unchanged.
            mask=Image.new('L',fg.size,255)
            from PIL import ImageDraw
            draw=ImageDraw.Draw(mask); fade=max(1,round(w*.035))
            for j in range(fade):
                a=round(255*j/fade)
                draw.line((0,j,w,j),fill=a)
                draw.line((0,fg.height-1-j,w,fg.height-1-j),fill=a)
            im.paste(fg,(0,y),mask)
        buf=io.BytesIO(); im.save(buf,format='WEBP',lossless=True,method=4)
        data=buf.getvalue()
        assert b'VP8L' in data[:32]
        assert Image.open(io.BytesIO(data)).convert('RGB').tobytes()==im.tobytes()
        png=io.BytesIO(); im.save(png,format='PNG',compress_level=6)
        digest=sha(data)
        name=f'title03-{orientation}-{w}x{h}-{digest[:12]}.webp'
        (OUT/name).write_bytes(data)
        records.append(dict(orientation=orientation,width=w,height=h,url='title-hq/'+name,bytes=len(data),sha256=digest,png_bytes=len(png.getvalue()),lossless=True,color_space='sRGB',method='Lanczos; landscape restrained unsharp; portrait soft extension',decoded_pixel_sha256=sha(im.tobytes())))
manifest=dict(source_id='f2655e10-bba6-42fd-90d1-4441ccc7dd33',source_sha256=SOURCE_SHA,original_png_sha256='7edc948ea76515f9ed68799cab72e1d41545d7c51550d9d87ec0878c7651ed50',source_dimensions=[1672,941],assets=records)
(OUT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
print(json.dumps(manifest,indent=2))
