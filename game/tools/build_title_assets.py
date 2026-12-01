"""Generate versioned lossless title assets from the approved original; no AI redraw."""
from pathlib import Path
from PIL import Image, ImageOps, ImageFilter, features
import hashlib, json, sys

source=Path("art/masters/variant3-source.webp")
out=Path(sys.argv[1])
out.mkdir(parents=True,exist_ok=True)
im=Image.open(source).convert("RGB")
assert im.size==(1672,941)
manifest={"source_sha256":hashlib.sha256(source.read_bytes()).hexdigest(),"source_size":list(im.size),"assets":{}}
for name,size in [("desktop",(3840,2160)),("desktop-2k",(2560,1440)),("mobile",(1440,2560)),("mobile-1x",(768,1366))]:
    if name.startswith("desktop"):
        a=ImageOps.fit(im,size,method=Image.Resampling.LANCZOS)
    else:
        a=ImageOps.fit(im,size,method=Image.Resampling.LANCZOS).filter(ImageFilter.GaussianBlur(65*size[0]/1440))
        fg=ImageOps.contain(im,size,method=Image.Resampling.LANCZOS)
        a.paste(fg,(0,(size[1]-fg.height)//2))
    a=a.filter(ImageFilter.UnsharpMask(radius=1.2,percent=45,threshold=4))
    path=out/(name+".webp")
    a.save(path,lossless=True,method=4)
    assert Image.open(path).convert("RGB").tobytes()==a.tobytes()
    b=path.read_bytes()
    manifest["assets"][name]={"size":list(size),"bytes":len(b),"sha256":hashlib.sha256(b).hexdigest(),"rgba_bytes":size[0]*size[1]*4,"format":"webp-lossless"}
(out/"manifest.json").write_text(json.dumps(manifest,indent=2)+"\n")
print(json.dumps(manifest))
