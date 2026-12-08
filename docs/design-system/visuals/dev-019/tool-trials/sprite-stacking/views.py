# Research demo only: a generic small courier ship drawn as 4 orthographic pixel views (not an approved ship design).
from PIL import Image, ImageDraw
L,Wd,Hh=34,20,12  # length (y in top), width (x), height
O='#1a1620'; HULL=['#3b4152','#6f7688','#a3aabb','#d6dbe6']; RUST=['#7a3a22','#b5562f','#d9773d']; AMB='#f2b45a'; GL='#5fb8a8'
def top():
    im=Image.new('RGBA',(Wd,L),(0,0,0,0)); d=ImageDraw.Draw(im)
    # front points DOWN: nose at bottom
    d.polygon([(7,0),(12,0),(16,6),(17,20),(13,31),(10,33),(9,33),(6,31),(2,20),(3,6)],fill=HULL[1],outline=O)
    d.polygon([(0,12),(4,10),(4,24),(0,22)],fill=RUST[1],outline=O); d.polygon([(19,12),(15,10),(15,24),(19,22)],fill=RUST[1],outline=O)
    d.rectangle([7,20,12,27],fill=GL,outline=O); d.line([9,3,9,18],fill=HULL[2]); d.line([10,3,10,18],fill=HULL[3])
    d.rectangle([6,1,8,3],fill=AMB); d.rectangle([11,1,13,3],fill=AMB)
    return im
def side():
    im=Image.new('RGBA',(L,Hh),(0,0,0,0)); d=ImageDraw.Draw(im)
    # front LEFT
    d.polygon([(0,7),(4,4),(14,3),(30,3),(33,5),(33,9),(4,10)],fill=HULL[1],outline=O)
    d.rectangle([5,3,12,5],fill=GL,outline=O); d.line([14,6,30,6],fill=HULL[2]); d.rectangle([24,8,30,10],fill=RUST[1],outline=O)
    d.rectangle([32,5,33,8],fill=AMB)
    return im
def front():
    im=Image.new('RGBA',(Wd,Hh),(0,0,0,0)); d=ImageDraw.Draw(im)
    d.polygon([(3,9),(3,4),(7,3),(12,3),(16,4),(16,9),(10,10),(9,10)],fill=HULL[1],outline=O)
    d.rectangle([0,6,3,9],fill=RUST[1],outline=O); d.rectangle([16,6,19,9],fill=RUST[1],outline=O); d.rectangle([7,4,12,6],fill=GL,outline=O)
    return im
def back():
    im=Image.new('RGBA',(Wd,Hh),(0,0,0,0)); d=ImageDraw.Draw(im)
    d.polygon([(3,9),(3,4),(7,3),(12,3),(16,4),(16,9),(10,10),(9,10)],fill=HULL[0],outline=O)
    d.rectangle([0,6,3,9],fill=RUST[0],outline=O); d.rectangle([16,6,19,9],fill=RUST[0],outline=O)
    d.rectangle([6,5,8,7],fill=AMB); d.rectangle([11,5,13,7],fill=AMB)
    return im
views=[top(),side(),front(),back()]; S=8; gap=40
w=sum(v.width*S for v in views)+gap*5; h=max(v.height for v in views)*S+80
sheet=Image.new('RGB',(w,h),'white'); x=gap
for v in views:
    big=v.resize((v.width*S,v.height*S),Image.NEAREST); sheet.paste(big,(x,40),big); x+=big.width+gap
sheet.save('/tmp/claude-0/s/580376454333/scratchpad/ext/out-stack/views.png'); print(sheet.size)
