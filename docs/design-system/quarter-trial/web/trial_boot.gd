extends Node
# Web trial only: open the Veyra surface directly (quarter-view trial), skipping title, opening and flight.
func _ready() -> void:
	var scene=load("res://flight.tscn").instantiate()
	add_child(scene)
	await get_tree().process_frame
	scene.paused=false
	scene.world.position=scene.world.MOON
	scene.world.velocity=Vector2.ZERO
	scene.begin(0,scene.action_rect().get_center())
	scene.end(0)
