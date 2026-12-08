#!/usr/bin/env python3
"""Build the bundled Galmuri pixel fonts (OFL 1.1) for the pixel UI (DEV-019).
Downloads the pinned npm package, keeps only glyphs the game's text uses.
Requires fonttools. Network only at build time, not gameplay."""
import hashlib, io, pathlib, tarfile, urllib.request
from fontTools import subset
from fontTools.ttLib import TTFont
ROOT = pathlib.Path(__file__).resolve().parents[1]
DEST = ROOT / "art/font-pixel"
URL = "https://registry.npmjs.org/galmuri/-/galmuri-2.40.3.tgz"
SHA256 = "7d6b2b8534d157dd5e4eb8e01145f7388c0383bed8a96f5ec719eaacf1f86816"
FACES = ["Galmuri11.ttf", "Galmuri11-Bold.ttf", "Galmuri9.ttf", "Galmuri7.ttf", "Galmuri14.ttf"]
TEXT_SOURCES = ["src/profile_locale.gd", "src/pixel_profile.gd"]
with urllib.request.urlopen(URL, timeout=60) as response:
    data = response.read()
assert hashlib.sha256(data).hexdigest() == SHA256, "galmuri package hash mismatch"
text = "".join((ROOT / p).read_text(encoding="utf-8") for p in TEXT_SOURCES)
text += "".join(chr(i) for i in range(32, 127)) + "·…“”‘’←→■□▶◀"
DEST.mkdir(parents=True, exist_ok=True)
with tarfile.open(fileobj=io.BytesIO(data)) as tar:
    for face in FACES:
        font = TTFont(io.BytesIO(tar.extractfile("package/dist/" + face).read()))
        opts = subset.Options()
        opts.name_IDs = ["*"]
        opts.name_legacy = True
        opts.hinting = False
        sub = subset.Subsetter(options=opts)
        sub.populate(text=text)
        sub.subset(font)
        font.save(DEST / face)
    (DEST / "OFL.txt").write_bytes(tar.extractfile("package/ofl.md").read())
print("pixel fonts:", ", ".join(f"{f} {(DEST / f).stat().st_size}" for f in FACES))
