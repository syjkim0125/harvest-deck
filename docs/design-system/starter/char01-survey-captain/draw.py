"""Draw the scanner pose on the project's native CHAR01-V05 female 96px base."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

out = Path(__file__).resolve().parent
im = Image.open(sys.argv[1]).convert("RGBA")
assert im.size == (96, 96)
d = ImageDraw.Draw(im)
def shape(color, *points):
    d.polygon(points, fill=color)

# Join pupil and upper lid; leave warm skin between the eyes and mouth.
for x,y in [(46,21),(56,20)]:
    d.rectangle((x,y,x+2,y+3),fill="#492f32")
    d.point((x+2,y+3),fill="#a86842")
    d.point((x,y),fill="#fff0d4")
d.line([(51,27),(53,28),(56,27)],fill="#ad6754")
# Folded front arm and gloved hand supporting a handheld survey instrument.
d.polygon([(61,49),(65,48),(68,53),(68,63),(64,64),(61,62)],fill=(0,0,0,0))
shape("#422e33",(60,46),(65,47),(66,52),(70,53),(73,49),(77,50),(77,55),(72,59),(65,58),(61,55))
shape("#d38e6e",(61,47),(64,47),(65,53),(69,54),(73,51),(74,54),(70,57),(65,56),(62,54))
shape("#f6bd8d",(62,48),(64,48),(65,52),(63,53))
# Instrument tilted towards the captain with one continuous teal display.
shape("#302c34",(66,42),(72,39),(78,44),(76,51),(71,54),(65,49))
shape("#85684f",(66,43),(72,40),(76,44),(72,49),(66,48))
shape("#355658",(67,44),(72,41),(74,44),(71,47),(67,47))
d.line([(68,45),(71,43),(73,43)],fill="#95d7c1")
shape("#60493e",(73,49),(76,47),(77,49),(76,53),(73,55),(71,54))
d.line([(73,51),(75,50)],fill="#d1a176")
im.save(out/"captain-survey-96.png")
im.resize((384,384),Image.Resampling.NEAREST).save(out/"captain-survey-preview.png")
