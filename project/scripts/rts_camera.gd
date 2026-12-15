extends Camera2D
## RTS-style camera.
## - Follow mode (default): stays on the hero.
## - Free mode: pan with the mouse at the screen edge or by holding the
##   middle mouse button and dragging.
## - Space toggles between the two modes.
## - Mouse wheel zooms in and out.

@export var follow_target: Node2D
@export var follow_speed: float = 6.0
@export var pan_speed: float = 900.0
@export var edge_margin: float = 16.0
@export var min_zoom: float = 0.4
@export var max_zoom: float = 1.6
@export var zoom_step: float = 0.1
## Half the map size. The camera can't look past the map edge.
@export var map_half_size: Vector2 = Vector2(1600, 1600)

var free_mode: bool = false
var _dragging: bool = false


func _ready() -> void:
	make_current()
	if follow_target == null:
		follow_target = get_tree().get_first_node_in_group("hero") as Node2D
	if follow_target != null:
		global_position = follow_target.global_position


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_camera"):
		free_mode = not free_mode
		GameState.message.emit("Camera: free" if free_mode else "Camera: following hero")
	elif event.is_action_pressed("camera_drag"):
		_dragging = true
		free_mode = true
	elif event.is_action_released("camera_drag"):
		_dragging = false
	elif event.is_action_pressed("zoom_in"):
		_change_zoom(zoom_step)
	elif event.is_action_pressed("zoom_out"):
		_change_zoom(-zoom_step)
	elif _dragging and event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		global_position -= motion.relative / zoom.x
		_clamp_to_map()


func _process(delta: float) -> void:
	if free_mode:
		if not _dragging:
			_edge_pan(delta)
	elif follow_target != null and is_instance_valid(follow_target):
		var weight := 1.0 - exp(-follow_speed * delta)  # smooth follow
		global_position = global_position.lerp(follow_target.global_position, weight)
	_clamp_to_map()


func _edge_pan(delta: float) -> void:
	var screen := get_viewport().get_visible_rect().size
	var mouse := get_viewport().get_mouse_position()
	var dir := Vector2.ZERO
	if mouse.x <= edge_margin:
		dir.x -= 1.0
	elif mouse.x >= screen.x - edge_margin:
		dir.x += 1.0
	if mouse.y <= edge_margin:
		dir.y -= 1.0
	elif mouse.y >= screen.y - edge_margin:
		dir.y += 1.0
	global_position += dir * pan_speed * delta / zoom.x


func _change_zoom(amount: float) -> void:
	var z := clampf(zoom.x + amount, min_zoom, max_zoom)
	zoom = Vector2(z, z)


func _clamp_to_map() -> void:
	global_position = global_position.clamp(-map_half_size, map_half_size)
