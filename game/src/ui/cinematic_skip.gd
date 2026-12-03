extends Control
## Approved opening-only cinematic navigation cue.
const UI = preload("res://src/ui/opening_style.gd")
var caption_font: Font = ThemeDB.fallback_font
var cue := ""
var fraction := 0.0
var reveal_alpha := 0.0
var geometry_updates := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func update_cue(message: String, amount: float, opacity: float) -> void:
	var next_fraction := clampf(amount,0.0,1.0)
	var next_alpha := clampf(opacity,0.0,1.0)
	# Opacity is a CanvasItem property; the dial geometry need not be rebuilt.
	if not is_equal_approx(reveal_alpha,next_alpha):
		reveal_alpha = next_alpha
		modulate.a = reveal_alpha
	if cue != message or not is_equal_approx(fraction,next_fraction):
		cue = message
		fraction = next_fraction
		geometry_updates += 1
		queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	var center := Vector2(w-24.0,h*0.5)
	# A local feathered scrim protects the text over both bright and dark plates.
	var dark := Color(UI.INK,0.76)
	var clear := Color(UI.INK,0.0)
	draw_polygon(PackedVector2Array([Vector2(0,5),Vector2(w-40,5),Vector2(w-40,h-5),Vector2(0,h-5)]),PackedColorArray([clear,dark,dark,clear]))
	draw_circle(center,20.0,Color(UI.INK,0.82),true,-1,true)
	draw_arc(center,16.0,0,TAU,48,Color(UI.BRASS,0.50),1.2,true)
	# Four compass ticks tie the action to the navigation language.
	for j in range(4):
		var v := Vector2.RIGHT.rotated(float(j)*PI/2.0)
		draw_line(center+v*13.0,center+v*16.0,UI.BRASS,1.0,true)
	if fraction > 0.0:
		draw_arc(center,16.0,-PI/2.0,-PI/2.0+TAU*fraction,48,UI.GOLD,2.8,true)
	for dx in [-4.0,3.0]:
		var p := center+Vector2(dx,0)
		draw_polyline(PackedVector2Array([p+Vector2(-3,-4),p+Vector2(2,0),p+Vector2(-3,4)]),UI.IVORY,1.6,true)
	var px := 15
	var tw := caption_font.get_string_size(cue,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if tw > w-58:
		px = 13
		tw = caption_font.get_string_size(cue,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var origin := Vector2(w-49.0-tw,h*0.5+4.0)
	draw_string_outline(caption_font,origin,cue,HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color(UI.INK,0.9))
	draw_string(caption_font,origin,cue,HORIZONTAL_ALIGNMENT_LEFT,-1,px,UI.IVORY)
