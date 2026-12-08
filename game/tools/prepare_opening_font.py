#!/usr/bin/env python3
"""Build the bundled, licensed medium-weight Noto Sans KR font for the opening.
Requires fonttools. Network only at build time, not gameplay."""
import hashlib, pathlib, tempfile, urllib.request
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
ROOT = pathlib.Path(__file__).resolve().parents[1]
DEST = ROOT / "art/opening"
PIN = "3be84ecb1cb6f259e6766badc72d86fcb28f5232"
BASE = f"https://raw.githubusercontent.com/google/fonts/{PIN}/ofl/notosanskr/"
def download(name, sha):
    with urllib.request.urlopen(BASE + name, timeout=60) as response:
        data = response.read()
    assert hashlib.sha1(f"blob {len(data)}\\0".replace("\\0", "\0").encode()+data).hexdigest() == sha, name
    return data
DEST.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory() as d:
    src = pathlib.Path(d) / "source.ttf"
    src.write_bytes(download("NotoSansKR%5Bwght%5D.ttf", "b386890ba945e1f39448a6b59f20c5d194f58808"))
    f = instantiateVariableFont(TTFont(src), {"wght":500}, inplace=True)
    opts = subset.Options()
    opts.name_IDs = ["*"]
    opts.name_legacy = True
    sub = subset.Subsetter(options=opts)
    text = (ROOT / "src/opening_locale.gd").read_text(encoding="utf-8") + (ROOT / "src/profile_locale.gd").read_text(encoding="utf-8") + (ROOT / "src/voyage_locale.gd").read_text(encoding="utf-8")
    sub.populate(text=text + "»•▸" + "".join(chr(i) for i in range(32,127)))
    sub.subset(f)
    f.save(DEST / "NotoSansKR-Medium.ttf")
(DEST / "OFL.txt").write_bytes(download("OFL.txt", "1c9f43281b8f216c5461fe9ac729afbade7724e4"))
