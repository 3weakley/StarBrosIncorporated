extends StaticBody2D
## A building that trains units one at a time from a queue.
## Used for the Base (trains workers, Q) and the Barracks (trains soldiers, E).
## Buildings appear instantly when placed (build time 0) for the prototype.

signal destroyed
signal queue_changed(count: int)

@export var building_name: String = "Base"
@export var unit_scene: PackedScene
@export var unit_cost: int = 25
@export var train_time: float = 3.0
@export var max_queue: int = 5
@export var max_hp: float = 600.0
## Input action that queues a unit (only works while this building is selected).
@export var train_action: String = "train_worker"
@export var is_base: bool = false
@export var click_radius: float = 44.0

var hp: float
var queue: int = 0
var progress: float = 0.0  # 0..1 of the unit being trained
var selected: bool = false

@onready var body: Polygon2D = $Body
@onready var spawn_point: Marker2D = $SpawnPoint


func _ready() -> void:
	hp = max_hp
	add_to_group("buildings")
	add_to_group("player_team")
	if is_base:
		add_to_group("base")


func _unhandled_input(event: InputEvent) -> void:
	if selected and event.is_action_pressed(train_action):
		queue_unit()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if queue <= 0:
		return
	progress += delta / train_time
	queue_redraw()
	if progress >= 1.0:
		progress = 0.0
		queue -= 1
		_spawn_unit()
		queue_changed.emit(queue)


func queue_unit() -> void:
	if unit_scene == null:
		return
	if queue >= max_queue:
		GameState.message.emit(building_name + ": queue is full")
		return
	if not GameState.spend(unit_cost):
		GameState.message.emit("Not enough minerals (need %d)" % unit_cost)
		return
	queue += 1
	queue_changed.emit(queue)


func _spawn_unit() -> void:
	var unit := unit_scene.instantiate() as Node2D
	get_parent().add_child(unit)
	unit.global_position = spawn_point.global_position + Vector2(randf_range(-16, 16), randf_range(-16, 16))


func set_selected(value: bool) -> void:
	selected = value
	queue_redraw()


func contains_point(point: Vector2) -> bool:
	return global_position.distance_to(point) <= click_radius


func take_damage(amount: float) -> void:
	if hp <= 0.0:
		return
	hp -= amount
	queue_redraw()
	if hp <= 0.0:
		destroyed.emit()
		if not is_base:
			queue_free()  # the base stays so main.gd can show "defeat"


func _draw() -> void:
	if selected:
		draw_arc(Vector2.ZERO, click_radius + 6.0, 0.0, TAU, 40, Color(0.3, 1.0, 0.4), 3.0)
	# Health bar.
	if hp < max_hp:
		var w := 70.0
		draw_rect(Rect2(-w / 2.0, -60.0, w, 6.0), Color(0.2, 0, 0))
		draw_rect(Rect2(-w / 2.0, -60.0, w * maxf(hp, 0.0) / max_hp, 6.0), Color(0.2, 0.9, 0.3))
	# Training progress bar.
	if queue > 0:
		var w2 := 60.0
		draw_rect(Rect2(-w2 / 2.0, 52.0, w2, 6.0), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-w2 / 2.0, 52.0, w2 * progress, 6.0), Color(0.4, 0.7, 1.0))
