extends RefCounted
## DEV-019 pixel UI kit: palette, Galmuri bitmap fonts and PIL-style drawing helpers.
## Coordinates are native pixels (inclusive corners like the approved mock's draw.py), drawn inside a PixelStage.
const FONT_DIR := "res://art/font-pixel/"
## Font key -> [file, size]. Sizes are each face's native bitmap size, so glyphs land on whole pixels.
const FACES := {
	"f11": ["Galmuri11.ttf",12], "f11b": ["Galmuri11-Bold.ttf",12], "f9": ["Galmuri9.ttf",10],
	"f7": ["Galmuri7.ttf",8], "f14": ["Galmuri14.ttf",15],
}
## Palette from docs/design-system/visuals/dev-019/pixel-mock/draw.py (D2 warm cyberpunk).
const C := {
	"wall0":Color("#1f2328"), "wall1":Color("#2c3438"), "wall2":Color("#3d4a4c"), "wall3":Color("#56676a"), "seam":Color("#171a1e"),
	"pipe0":Color("#4a3a52"), "pipe1":Color("#6e5878"), "pipe2":Color("#9a82a0"),
	"panel":Color("#25272d"), "pline":Color("#5a5f66"), "plite":Color("#7d838a"), "title":Color("#31343b"),
	"ink":Color("#d7dcdc"), "mute":Color("#8d9496"),
	"amber":Color("#f2b45a"), "amberd":Color("#7a4a22"), "amberbg":Color("#2e1d12"), "rust":Color("#b5562f"), "rustl":Color("#d9773d"),
	"teal":Color("#5fb8a8"), "tealb":Color("#8fe3cf"), "teald":Color("#2f5c56"),
	"paper":Color("#e6dfcf"), "paper2":Color("#cfc6b0"), "pink":Color("#2a2622"), "red":Color("#a8322c"), "redl":Color("#c94a3e"),
	"green":Color("#6be36b"), "navy":Color("#23202e"), "navy2":Color("#2d2a3b"),
	"cell":Color("#d6ceba"), "cellline":Color("#b8ae96"), "faded":Color("#7d7462"), "ally":Color("#4f8a6e"),
	"well":Color("#16181c"), "shadow":Color("#121417"), "ring":Color("#8a8f94"),
}

## Smooth body text (DEV-019 option C, approved 2026-12-08): dialogue and answer text use the opening's
## Noto Sans KR, drawn by the PixelStage overlay at screen resolution. Key -> size in native pixels.
const BODY_FONT := "res://art/opening/NotoSansKR-Medium.ttf"
const BODY := {"b10":10, "b9":9}

static var _fonts := {}
static var _body: Font

## Galmuri faces with antialiasing and hinting off; missing files fall back to the engine font.
static func font(key: String) -> Font:
	if _fonts.has(key):
		return _fonts[key]
	var path: String = FONT_DIR + FACES[key][0]
	var f: Font = ThemeDB.fallback_font
	if ResourceLoader.exists(path):
		var ff := load(path) as FontFile
		if ff != null:
			ff = ff.duplicate() as FontFile
			ff.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			ff.hinting = TextServer.HINTING_NONE
			ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			ff.force_autohinter = false
			ff.generate_mipmaps = false
			ff.multichannel_signed_distance_field = false
			f = ff
	_fonts[key] = f
	return f

static func has_pixel_fonts() -> bool:
	return ResourceLoader.exists(FONT_DIR + "Galmuri11.ttf")

static func size_of(key: String) -> int:
	return FACES[key][1]

static func col(c) -> Color:
	return C[c] if c is String else c

static func width(s: String, key: String) -> int:
	if BODY.has(key):
		return body_width(s,key)
	return int(ceil(font(key).get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size_of(key)).x))

## Body face with the engine's normal antialiasing; missing file falls back to the engine font.
static func body_font() -> Font:
	if _body == null:
		_body = load(BODY_FONT) as Font if ResourceLoader.exists(BODY_FONT) else ThemeDB.fallback_font
	return _body

## Width of body text in native pixels, measured at 4x for precision (glyph widths scale linearly).
static func body_width(s: String, key: String) -> int:
	var px: int = BODY[key]
	return int(ceil(body_font().get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px*4).x/4.0))

## Draws one body line in an overlay canvas: left edge and vertical centre given in overlay units,
## size in physical pixels times unit (overlay units per physical pixel).
static func body_line(ci: CanvasItem, left_mid: Vector2, s: String, phys_px: float, unit: float, c) -> void:
	var f := body_font()
	var sz := maxi(1,roundi(phys_px*unit))
	var asc := f.get_ascent(sz)
	var desc := f.get_descent(sz)
	ci.draw_string(f,Vector2(left_mid.x,left_mid.y+(asc-desc)*0.5),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col(c))

## Text with a PIL-style anchor: first letter l/m/r (horizontal), second a/m (ascender top / middle).
static func text(ci: CanvasItem, x: int, y: int, s: String, key: String = "f11", c = "ink", anchor: String = "la") -> void:
	var f := font(key)
	var px := size_of(key)
	var w := width(s,key)
	var asc := f.get_ascent(px)
	var desc := f.get_descent(px)
	var bx := x
	match anchor[0]:
		"m": bx = x - w/2
		"r": bx = x - w
	var by := y + asc if anchor[1] == "a" else y + (asc - desc) * 0.5
	ci.draw_string(f,Vector2(bx,roundi(by)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col(c))

## Greedy wrap; breaks at the last space when the line has one (Korean and English).
static func wrap(s: String, key: String, max_w: int) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for ch in s:
		if width(line+ch,key) > max_w and not line.is_empty():
			var i := line.rfind(" ")
			if i > 0:
				out.append(line.substr(0,i))
				line = line.substr(i+1) + ch
			else:
				out.append(line)
				line = ch.strip_edges(true,false)
		else:
			line += ch
	out.append(line)
	return out

## Filled and/or outlined rectangle with inclusive corners (x0,y0)-(x1,y1), like PIL.
static func rect(ci: CanvasItem, x0: int, y0: int, x1: int, y1: int, fill = null, outline = null) -> void:
	if fill != null:
		ci.draw_rect(Rect2(x0,y0,x1-x0+1,y1-y0+1),col(fill))
	if outline != null:
		var o := col(outline)
		ci.draw_rect(Rect2(x0,y0,x1-x0+1,1),o)
		ci.draw_rect(Rect2(x0,y1,x1-x0+1,1),o)
		ci.draw_rect(Rect2(x0,y0,1,y1-y0+1),o)
		ci.draw_rect(Rect2(x1,y0,1,y1-y0+1),o)

static func point(ci: CanvasItem, x: int, y: int, c) -> void:
	ci.draw_rect(Rect2(x,y,1,1),col(c))

## Bresenham line, one native pixel wide.
static func line(ci: CanvasItem, x0: int, y0: int, x1: int, y1: int, c) -> void:
	var dx := absi(x1-x0)
	var dy := -absi(y1-y0)
	var sx := 1 if x0 < x1 else -1
	var sy := 1 if y0 < y1 else -1
	var err := dx + dy
	var color := col(c)
	while true:
		ci.draw_rect(Rect2(x0,y0,1,1),color)
		if x0 == x1 and y0 == y1:
			return
		var e2 := 2*err
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy

static func poly(ci: CanvasItem, pts: Array, fill, outline = null) -> void:
	var arr := PackedVector2Array()
	for p in pts:
		arr.append(Vector2(p[0],p[1]))
	ci.draw_colored_polygon(arr,col(fill))
	if outline != null:
		for i in range(pts.size()):
			var a = pts[i]
			var b = pts[(i+1) % pts.size()]
			line(ci,a[0],a[1],b[0],b[1],outline)

## Station wall: riveted plates, a purple pipe along the top and a few fixed grime specks (fewer since
## 2026-12-08: single dark pixels read as noise on phones).
static func wall(ci: CanvasItem, w: int, h: int) -> void:
	rect(ci,0,0,w,h,"wall1")
	for x in range(0,w,40):
		line(ci,x+39,0,x+39,h,"seam")
		line(ci,x,0,x,h,"wall2")
		for y in range(10,h,60):
			point(ci,x+4,y,"wall3")
			point(ci,x+34,y,"wall3")
	rect(ci,0,6,w,11,"pipe1")
	line(ci,0,6,w,6,"pipe2")
	line(ci,0,11,w,11,"pipe0")
	for x in range(18,w,52):
		rect(ci,x,4,x+4,13,"pipe0")
		line(ci,x,4,x+4,4,"pipe2")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in range(maxi(30,w*h/3200)):
		point(ci,rng.randi_range(0,w-1),rng.randi_range(0,h-1),"wall0")

static func frame(ci: CanvasItem, x: int, y: int, w: int, h: int, fill = "panel", outline = "pline", lite = "plite") -> void:
	rect(ci,x,y,x+w-1,y+h-1,fill,outline)
	line(ci,x+1,y+1,x+w-2,y+1,lite)

## Dialogue window with a title strip and a decorative close box.
static func window(ci: CanvasItem, x: int, y: int, w: int, h: int, title: String) -> void:
	frame(ci,x,y,w,h)
	rect(ci,x+1,y+1,x+w-2,y+13,"title")
	line(ci,x+1,y+14,x+w-2,y+14,"pline")
	text(ci,x+w/2,y+8,title,"f9","ink","mm")
	var bx := x+w-12
	rect(ci,bx,y+3,bx+8,y+11,null,"plite")
	line(ci,bx+2,y+5,bx+6,y+9,"ink")
	line(ci,bx+6,y+5,bx+2,y+9,"ink")

## Monitor picture drawn into an Image (code-native, PIXEL-ART-01): sky gradient, stars, a planet edge,
## asteroids, and on the distress-signal question the derelict with its beacon from the approved mock.
static func scene_image(w: int, h: int, derelict: bool, seed_value: int) -> Image:
	var im := Image.create(w,h,false,Image.FORMAT_RGBA8)
	for j in range(h):
		var t := float(j)/float(h)
		im.fill_rect(Rect2i(0,j,w,1),Color8(int(11+17*t),int(15+9*t),int(30+26*t)))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in range(40*w*h/(206*96)):
		im.set_pixel(rng.randi_range(0,w-1),rng.randi_range(0,h-1),Color("#c9d4ff") if rng.randf() < 0.7 else Color.WHITE)
	var rx := w*0.55
	var ry := h*0.75
	for j in range(h):
		for i in range(w):
			var dx := i - w*1.05
			var dy := j - h*1.25
			var e := dx*dx/(rx*rx) + dy*dy/(ry*ry)
			if e < 1.0:
				im.set_pixel(i,j,C.navy2 if e > 0.93 else Color("#4a3a6e"))
	for a in [[20,60,5],[46,72,3],[150,18,4],[170,30,2]]:
		_disc(im,a[0]*w/206,a[1]*h/96,a[2],Color("#5b5560"))
		_px(im,a[0]*w/206-a[2]/2,a[1]*h/96-a[2]/2,Color("#8a8290"))
	if derelict:
		var sx := 70*w/206
		var sy := 38*h/96
		_fill_poly(im,[[sx,sy+10],[sx+40,sy+4],[sx+58,sy+10],[sx+40,sy+16]],Color("#6f7688"))
		for x in range(sx+6,sx+41):
			_px(im,x,sy+9-int((x-sx-6)*4/34),Color("#a3aabb"))
		im.fill_rect(Rect2i(sx+14,sy+8,13,5),Color("#2a2e3a"))
		_fill_poly(im,[[sx+36,sy+5],[sx+42,sy-4],[sx+46,sy+6]],Color("#535a6c"))
		_fill_poly(im,[[sx+34,sy+15],[sx+42,sy+24],[sx+45,sy+13]],Color("#484e5f"))
		for rr in [[6,"#5a1f2a"],[4,"#9c2f34"],[2,"#ff6a5a"]]:
			_disc(im,sx+58,sy+10,rr[0],Color(rr[1]))
		_px(im,sx+58,sy+10,Color("#ffe1d9"))
	return im

static func _px(im: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
		im.set_pixel(x,y,c)

static func _disc(im: Image, cx: int, cy: int, r: int, c: Color) -> void:
	for y in range(-r,r+1):
		for x in range(-r,r+1):
			if x*x + y*y <= r*r:
				_px(im,cx+x,cy+y,c)

static func _fill_poly(im: Image, pts: Array, c: Color) -> void:
	var poly := PackedVector2Array()
	for p in pts:
		poly.append(Vector2(p[0],p[1]))
	var box := Rect2(poly[0],Vector2.ZERO)
	for p in poly:
		box = box.expand(p)
	for y in range(int(box.position.y),int(box.end.y)+1):
		for x in range(int(box.position.x),int(box.end.x)+1):
			if Geometry2D.is_point_in_polygon(Vector2(x+0.5,y+0.5),poly):
				_px(im,x,y,c)
