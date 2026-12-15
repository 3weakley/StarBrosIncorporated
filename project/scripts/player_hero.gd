extends CharacterBody2D
## The hero you control. Moves with WASD and AUTOMATICALLY shoots the
## nearest enemy in range (like Vampire Survivors).

signal health_changed(hp: float, max_hp: float)
signal died

@export var speed: float = 230.0
@export var max_hp: float = 120.0
@export var damage: float = 10.0
@export var attack_range: float = 240.0
@export var attack_cooldown: float = 0.45  # seconds between shots

var hp: float
var _cooldown: float = 0.0
var _shot_flash: float = 0.0      # shows the shot line for a moment
var _shot_target: Vector2 = Vector2.ZERO

@onready var body: Polygon2D = $Body


func _ready() -> void:
	add_to_group("hero")
	add_to_group("player_team")
	hp = max_hp
	health_changed.emit(hp, max_hp)


func _physics_process(delta: float) -> void:
	# 1. Move with WASD (or arrow keys).
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed * GameState.hero_speed_mult
	move_and_slide()

	# 2. Auto-attack the nearest enemy.
	_cooldown -= delta
	if _cooldown <= 0.0:
		var target := find_nearest_enemy()
		if target != null:
			shoot(target)
			_cooldown = attack_cooldown / GameState.hero_fire_rate_mult

	if _shot_flash > 0.0:
		_shot_flash -= delta
		queue_redraw()


func find_nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_dist := attack_range * GameState.hero_range_mult
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node2D
		if enemy == null or not is_instance_valid(enemy):
			continue
		var d := global_position.distance_to(enemy.global_position)
		if d < best_dist:
			best_dist = d
			best = enemy
	return best


func shoot(target: Node2D) -> void:
	if target.has_method("take_damage"):
		target.take_damage(damage * GameState.hero_damage_mult)
	_shot_target = to_local(target.global_position)
	_shot_flash = 0.08
	queue_redraw()


func take_damage(amount: float) -> void:
	if hp <= 0.0:
		return
	hp -= amount
	health_changed.emit(hp, max_hp)
	body.modulate = Color(1, 0.5, 0.5)
	get_tree().create_timer(0.1).timeout.connect(func() -> void: body.modulate = Color.WHITE)
	if hp <= 0.0:
		died.emit()


func heal(amount: float) -> void:
	hp = minf(hp + amount, max_hp)
	health_changed.emit(hp, max_hp)


func increase_max_hp(amount: float) -> void:
	max_hp += amount
	heal(amount)


func _draw() -> void:
	# Range ring (faint) and the shot line.
	draw_arc(Vector2.ZERO, attack_range * GameState.hero_range_mult, 0.0, TAU, 48, Color(1, 1, 1, 0.06), 2.0)
	if _shot_flash > 0.0:
		draw_line(Vector2.ZERO, _shot_target, Color(1.0, 0.95, 0.4), 3.0)
