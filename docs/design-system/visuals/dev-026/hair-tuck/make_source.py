"""Source for the paint scripts: the companion reference master shrunk to native height 427 (Lanczos), as ref_screen.gd fit() does."""
from PIL import Image
im = Image.open("game/art/ref-screens/companion.webp").convert("RGB")
im.resize((round(im.width*427/900), 427), Image.LANCZOS).save("companion_427.png")
