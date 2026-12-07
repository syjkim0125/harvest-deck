"""Reproducible title derivatives; run after web export, never pack HQ into PCK.

Title 04 (2026-12-07): separate portrait and landscape source plates supplied by the
user (generated with Gemini, menu text removed by the user), after the visible
corner mark is removed by tools/clean_title04_mark.py (*-clean.webp). Each orientation is
center-cropped to its exact target ratio and resized with Lanczos; no extension or
repainting. Earlier title03 derivatives are no longer produced.
"""
from pathlib import Path
from PIL import Image, ImageFilter
import hashlib, json, io
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'build/web/title-hq'
SOURCES={
    'portrait':dict(path=ROOT/'art-source/title04-portrait-clean.webp',sha='11f5e300f9a7151d629540c4e37fc26c09e5dfd8d5e3606c43d894864dec15e7',size=(1536,2752),original_png_sha256='559c8aedb32aa7a82c7fd5b89888e11067951a8e3e36989f36fb61cafea8a96d',tiers=[(1080,1920),(1440,2560)]),
    'landscape':dict(path=ROOT/'art-source/title04-landscape-clean.webp',sha='31668a1795452ef87343f24c8ccf6dbe9f3ae1fde3ff2faf7931e4c033ee103c',size=(2752,1536),original_png_sha256='82fd1348d3b6766d03bbcc668f48b948ea34847518adbf75816f4dd7041526cd',tiers=[(1920,1080),(2560,1440),(3840,2160)]),
}
def sha(b): return hashlib.sha256(b).hexdigest()
def fit(src,w,h):
    # Center-crop to the target ratio (a few pixels at most), then resize.
    target=w/h
    if src.width/src.height>target:
        cw=round(src.height*target); left=(src.width-cw)//2
        src=src.crop((left,0,left+cw,src.height))
    else:
        ch=round(src.width/target); top=(src.height-ch)//2
        src=src.crop((0,top,src.width,top+ch))
    im=src.resize((w,h),Image.Resampling.LANCZOS)
    if w<src.width:
        im=im.filter(ImageFilter.UnsharpMask(radius=0.7,percent=30,threshold=3))
    return im
OUT.mkdir(parents=True,exist_ok=True)
records=[]; sources={}
for orientation,spec in SOURCES.items():
    raw=spec['path'].read_bytes()
    assert sha(raw)==spec['sha'],orientation
    src=Image.open(io.BytesIO(raw)).convert('RGB')
    assert src.size==spec['size']
    sources[orientation]=dict(file=spec['path'].name,sha256=spec['sha'],original_png_sha256=spec['original_png_sha256'],dimensions=list(spec['size']))
    for w,h in spec['tiers']:
        im=fit(src,w,h)
        buf=io.BytesIO(); im.save(buf,format='WEBP',lossless=True,method=4)
        data=buf.getvalue()
        assert b'VP8L' in data[:32]
        assert Image.open(io.BytesIO(data)).convert('RGB').tobytes()==im.tobytes()
        png=io.BytesIO(); im.save(png,format='PNG',compress_level=6)
        digest=sha(data)
        name=f'title04-{orientation}-{w}x{h}-{digest[:12]}.webp'
        (OUT/name).write_bytes(data)
        records.append(dict(orientation=orientation,width=w,height=h,url='title-hq/'+name,bytes=len(data),sha256=digest,png_bytes=len(png.getvalue()),lossless=True,color_space='sRGB',method='center crop to ratio; Lanczos; restrained unsharp when downscaling',decoded_pixel_sha256=sha(im.tobytes())))
manifest=dict(source_id='title04-2026-12-07',sources=sources,assets=records)
(OUT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
print(json.dumps(manifest,indent=2))
