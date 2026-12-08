extends Control
## DEV-019 integer-scale stage for native pixel screens.
## The screen is drawn at native resolution inside a SubViewport (nearest filtering, no font oversampling),
## then shown at a whole-number scale k of physical pixels, so every art pixel is exactly k x k on screen.
## The rest of the game keeps the project's canvas_items stretch. Body text (dialogue, answers) is the one
## smooth layer, approved after comparison on 2026-12-08 (DEV-019 option C, PIXEL-ART-01 mixing rule): the
## screen lists it in draw_overlay() and the stage draws it above the pixels at screen resolution.
const DESIGN := Vector2i(240,427)
var viewport: SubViewport
var view: TextureRect
var overlay: Control
var screen: Control
var k := 1
var native := DESIGN
## Canvas -> physical transform of the root (canvas_items stretch); read from the engine, not assumed.
var _scale := Vector2.ONE
var _origin := Vector2.ZERO
var _offset := Vector2.ZERO
var backdrop := Color("#1f2328")

func _init(content: Control) -> void:
	screen = content

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport = SubViewport.new()
	viewport.disable_3d = true
	viewport.transparent_bg = false
	viewport.snap_2d_transforms_to_pixel = true
	viewport.snap_2d_vertices_to_pixel = true
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	viewport.gui_disable_input = true
	add_child(viewport)
	viewport.add_child(screen)
	view = TextureRect.new()
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.texture = viewport.get_texture()
	add_child(view)
	overlay = Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.draw.connect(_draw_overlay)
	add_child(overlay)
	screen.draw.connect(overlay.queue_redraw)
	resized.connect(_fit)
	get_viewport().size_changed.connect(_fit)
	_fit()

## Physical pixel size of the window (canvas units times the project stretch).
func physical_size() -> Vector2:
	var visible := get_viewport_rect().size
	var phys := Vector2(get_window().size) if get_window() != null else Vector2.ZERO
	# Headless runs report a dummy window; use the canvas size there.
	if phys.x <= 0.0 or phys.y <= 0.0 or visible.x <= 0.0 or DisplayServer.get_name() == "headless":
		return visible
	return phys

## Whole-number scale that fits the design size; never below 1.
static func scale_for(phys: Vector2) -> int:
	return maxi(1,int(floor(minf(phys.x/DESIGN.x,phys.y/DESIGN.y))))

func _fit() -> void:
	var visible := get_viewport_rect().size
	if visible.x <= 0.0:
		return
	var phys := physical_size()
	_scale = Vector2.ONE
	_origin = Vector2.ZERO
	if phys != visible:
		var xf := get_viewport().get_final_transform()
		_scale = Vector2(xf.x.x,xf.y.y)
		_origin = xf.origin
		if _scale.x <= 0.0 or _scale.y <= 0.0:
			_scale = phys / visible
			_origin = Vector2.ZERO
	k = scale_for(phys)
	native = Vector2i(maxi(DESIGN.x,int(phys.x)/k),maxi(DESIGN.y,int(phys.y)/k))
	viewport.size = native
	screen.size = Vector2(native)
	# Anchored at the top-left physical pixel: the leftover (< k pixels) shows the backdrop on the right and bottom.
	# Centring by a fraction of a canvas unit lets the engine round the position differently from this mapping.
	_offset = Vector2.ZERO
	# Position and size are in canvas units; multiplying by the stretch lands them on whole physical pixels.
	view.position = to_root(Vector2.ZERO) - global_position
	view.size = Vector2(native*k) / _scale
	queue_redraw()
	screen.queue_redraw()
	overlay.queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),backdrop)

func _draw_overlay() -> void:
	if screen.has_method("draw_overlay"):
		screen.draw_overlay(overlay,self)

## Native pixel position -> overlay position (canvas units).
func to_overlay(pos: Vector2) -> Vector2:
	return to_root(pos) - overlay.global_position

## Canvas units per physical pixel, vertically (for overlay font sizes).
func unit() -> float:
	return 1.0/_scale.y

## Root canvas position -> native pixel position.
func to_native(pos: Vector2) -> Vector2:
	return ((pos*_scale + _origin) - _offset) / float(k)

## Native pixel position -> root canvas position.
func to_root(pos: Vector2) -> Vector2:
	return (pos*float(k) + _offset - _origin) / _scale

func pixel_report() -> Dictionary:
	var smooth := []
	if screen.has_method("smooth_rects"):
		for r in screen.smooth_rects():
			smooth.append([int(r.position.x),int(r.position.y),int(r.size.x),int(r.size.y)])
	return {"k":k,"native":[native.x,native.y],"scale":[_scale.x,_scale.y],"origin":[_origin.x,_origin.y],"offset":[_offset.x,_offset.y],"smooth":smooth}
