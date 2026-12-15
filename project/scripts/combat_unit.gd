extends CharacterBody2D
## A simple soldier. Follows the hero (or guards the base when stance = Guard, F key),
## chases enemies that come close, and shoots them automatically.

@export var speed: float = 170.0
@export var max_hp: float = 60.0
@export var damage: float = 8.0
@export var attack_range: float = 190.0
@export var attack_cooldown: float = 0.7
@export var aggro_range: float = 320.0   # will chase enemies this close to where it stands
@export var follow_distance: float = 90.0

var hp: float
var _cooldown: float = 0.0
var _shot_flash: float = 0.0
var _shot_target: Vector2 = Vector2.ZERO

@onready var body: Polygon2D = $Body


func _ready() -> void:
	add_to_group("soldiers")
	add_to_group("player_team")
	hp = max_hp


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	var anchor := _anchor()
	var enemy := _nearest_enemy(anchor)

	if enemy != null:
		var dist := global_position.distance_to(enemy.global_position)
		if dist > attack_range:
			_walk_to(enemy.global_position, 0.0)
		else:
			velocity = Vector2.ZERO
			if _cooldown <= 0.0:
				_shoot(enemy)
	elif anchor != null and global_position.distance_to(anchor.global_position) > follow_distance:
		_walk_to(anchor.global_position, follow_distance)
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	if _shot_flash > 0.0:
		_shot_flash -= delta
		queue_redraw()


## Where the army gathers: the hero, or the base in Guard mode.
func _anchor() -> Node2D:
	var group := "hero" if GameState.army_follows_hero else "base"
	var node := get_tree().get_first_node_in_group(group) as Node2D
	if node == null:
		node = get_tree().get_first_node_in_group("base") as Node2D
	return node


## Nearest enemy that is close to the anchor (so soldiers don't wander off chasing).
func _nearest_enemy(anchor: Node2D) -> Node2D:
	var center := anchor.global_position if anchor != null else global_position
	var best: Node2D = null
	var best_dist := INF
	for n in get_tree().get_nodes_in_group("enemies"):
		var enemy := n as Node2D
		if center.distance_to(enemy.global_position) > aggro_range:
			continue
		var d := global_position.distance_to(enemy.global_position)
		if d < best_dist:
			best_dist = d
			best = enemy
	return best


func _walk_to(target: Vector2, stop_distance: float) -> void:
	if global_position.distance_to(target) <= stop_distance:
		velocity = Vector2.ZERO
	else:
		velocity = global_position.direction_to(target) * speed


func _shoot(enemy: Node2D) -> void:
	_cooldown = attack_cooldown
	if enemy.has_method("take_damage"):
		enemy.take_damage(damage * GameState.unit_damage_mult)
	_shot_target = to_local(enemy.global_position)
	_shot_flash = 0.08
	queue_redraw()


func take_damage(amount: float) -> void:
	hp -= amount
	body.modulate = Color(1, 0.5, 0.5)
	get_tree().create_timer(0.1).timeout.connect(func() -> void:
		if is_instance_valid(body):
			body.modulate = Color.WHITE)
	if hp <= 0.0:
		queue_free()


func _draw() -> void:
	if _shot_flash > 0.0:
		draw_line(Vector2.ZERO, _shot_target, Color(0.6, 0.8, 1.0), 2.0)
