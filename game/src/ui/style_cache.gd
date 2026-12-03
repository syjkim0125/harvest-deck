extends RefCounted
## Scene-local bounded cache of immutable StyleBoxFlat instances.
## Cache keys preserve exact Color and geometry; never quantize approved colors.
const LIMIT := 64
var entries: Dictionary = {}
var creations := 0
func get_style(fill: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var key := [fill,border,width,radius]
	if entries.has(key):
		return entries[key]
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	creations += 1
	if entries.size() < LIMIT:
		entries[key] = style
	return style
