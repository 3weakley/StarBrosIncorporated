extends CharacterBody2D
## A worker unit. It finds the nearest mineral patch, mines it,
## carries the minerals back to the base, and repeats. No clicking needed.

enum State { SEEK, TO_NODE, MINING, TO_BASE }

@export var speed: float = 130.0
@export var carry_capacity: int = 8
@export var mine_time: float = 1.2     # seconds spent mining one load
@export var reach_distance: float = 34.0

var state: State = State.SEEK
var node: Node2D = null
var base: Node2D = null
var carrying: int = 0
var _mine_timer: float = 0.0

@onready var bag: Polygon2D = $Bag


func _ready() -> void:
	add_to_group("workers")
	add_to_group("player_team")
	base = get_tree().get_first_node_in_group("base") as Node2D


func _physics_process(delta: float) -> void:
	var move_speed := speed * GameState.worker_speed_mult
	match state:
		State.SEEK:
			node = _nearest_node()
			if node != null:
				state = State.TO_NODE

		State.TO_NODE:
			if not is_instance_valid(node):
				state = State.SEEK  # patch ran out, find another
			elif _move_toward(node.global_position, move_speed):
				state = State.MINING
				_mine_timer = mine_time

		State.MINING:
			velocity = Vector2.ZERO
			if not is_instance_valid(node):
				state = State.TO_BASE if carrying > 0 else State.SEEK
			else:
				_mine_timer -= delta
				if _mine_timer <= 0.0:
					carrying = node.harvest(carry_capacity)
					state = State.TO_BASE if carrying > 0 else State.SEEK

		State.TO_BASE:
			if base == null or not is_instance_valid(base):
				base = get_tree().get_first_node_in_group("base") as Node2D
			elif _move_toward(base.global_position, move_speed):
				GameState.add_minerals(carrying)
				carrying = 0
				state = State.SEEK

	move_and_slide()
	bag.visible = carrying > 0  # show a little bag when carrying


## Walks toward a point. Returns true when we are close enough.
func _move_toward(target: Vector2, move_speed: float) -> bool:
	if global_position.distance_to(target) <= reach_distance:
		velocity = Vector2.ZERO
		return true
	velocity = global_position.direction_to(target) * move_speed
	return false


func _nearest_node() -> Node2D:
	var best: Node2D = null
	var best_dist := INF
	for n in get_tree().get_nodes_in_group("resource_nodes"):
		var patch := n as Node2D
		var d := global_position.distance_squared_to(patch.global_position)
		if d < best_dist:
			best_dist = d
			best = patch
	return best
