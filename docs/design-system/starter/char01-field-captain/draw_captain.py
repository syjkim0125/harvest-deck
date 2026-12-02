"""Render the captain's native 64px field pose from hand-placed pixel clusters."""
from PIL import Image

palette = dict(zip("xhdcbgarskptyviulmo", [
    "291f2b","4b2d34","744338","ab6443","d39758","ffda88",
    "ad4738","ef8053","874d40","ce8462","f4bc89","ffddb0",
    "756879","453e50","a79483","dfceb0","fff0cc","586669","9bc1b4"]))
sprite = Image.new("RGBA", (64, 64))

def layer(x, y, rows):
    for dy, row in enumerate(rows.strip("\n").splitlines()):
        for dx, token in enumerate(row):
            if token != ".":
                sprite.putpixel((x + dx, y + dy), tuple(bytes.fromhex(palette[token])) + (255,))

# Heavy boots, staggered hips, rear leg in shadow.
layer(22,39,"""
...xxxxxxxxxxxxxx
..xdddddddddddddxx
..xdhiiivvviiiiiix
..xiiiivvxxiiivvvx
.xiiivvvvx.xivvvvx
.xviviivx..xivllvx
.xvviiivx..xiviivx
.xiivvvx...xiiiivx
.xiiiivx...xiivvvx
.xhdddhx...xhhdddx
.xdcbbdx...xdcbcbx
.xhdddhx...xhdddhx
.xdcbddx...xddccdx
.xhddddx...xhdcddxx
xxddccddx..xhddcccdxx
xdddcccdx..xhhddccccx
xhhhhhdxx..xxxxxxxxxx
xxxxxxxx
""")
# Scarf tails and cream workwear, cross-body strap and hip pouch.
layer(13,24,"""
.............xxxxxxx
............xhhhhhhxx
.........xxxaarrrrhxxx
......xxxaasssaarxuuumxx
....xxaarrrrraaxxummlmmux
..xxarrasraxx.xummlummmmux
.xarrrrxxx...xummdlummmmmx
xarrxxx.....xummddumllmmlx
xxx........xummlbdlmllumux
..........xummuxdblmmulux
.........xumuuxxdbumlulux
.........xlllxx.xdbumluux
.........xkppx..xdddddddx
.........xpttx..xccdggddxx
.........xhhcx.xdddhgbhddx
.........xdddx.xcbcdxxdddx
..........xxx..xdccdx.xddx
...............xhhhxx..xx
""")
# Forward bent arm, glove, and open-ended field spanner.
layer(36,30,"""
.xx
xumux
xmmmlx
xulluux........xx..x
.xxpppx.......xouxox
..xtttpxxxx..xooooox
...xkttdddcxxoouuxx
....xhhdbbddoouxx
.....xxhdddxxx
.......xxxx
""")
# Ponytail, flyaways, tied base. Slight diagonal counterbalances the tool.
layer(10,6,"""
.........xxxxx
......xxxcccddxxx
....xxccbbccdddddxx
...xdcbcccccddhddhxx
..xdccdddddccdhhhhdx
.xdccddhhdcccdhhdhdx
.xccddhhxccdddhdhhx
xccddhhx.xcddhhx
xdcdhhx..xddhhx
xdddhhx..xdhhx
.xddhhx...xhhx
.xdhdhxx...xx
..xhdhdx
...xhhddx
....xxhhx
......xxx
""")
# Turned head. Two eyes, warm cheek, directional fringe and separate brass lenses.
layer(21,4,"""
.........xxxxxxx
......xxxcccccddxxx
....xxccbbcccdccddxx
...xdcccccddccdcccddx
..xdccdddhdddcbbcccdxx
.xdccdddhdhcccbcccdddx
.xccdhxxbbbxxddxxbbxxdx
xdcdhxbggoobxhhxbggobxx
xddhhxboulloxbbxoollox
xddhhdxbuoobxhhxboobxx
.xdhhdhxxxxxdccddxxxpx
.xdhhdcccddcbccdddpppx
..xhddccddccdddhpptttx
..xhddcdddhdhhptttyttx
..xhhdddhhpttttttttttx
...xhhhxxptytxxtttyxxx
...xhxptkptypoxtttypox
....xxttpptyphxtttypxx
.....xppppttttptyttttx
......xxppptttttyttttx
........xkpppttttpkkx
.........xkkpptttttx
..........xxkkpppxx
............xxxxx
""")
layer(25,25,"""
..xxxxxxxxx
.xaaassssrrxx
xarrrssrrrraax
.xrarrrrrraax
..xxrraaaxxx
....xxxxx
""")
sprite.save("captain-field-64.png")
sprite.resize((384, 384), Image.Resampling.NEAREST).save("captain-field-preview.png")
