extends CharacterBody2D
## An enemy. Walks toward the base, but switches to the hero if the hero
## comes close. Attacks whatever it touches. Drops an XP orb when it dies.

@export var speed: float = 90.0
@export var max_hp: float = 30.0
@export var damage: float = 6.0
@export var attack_cooldown: float = 1.0
@export var attack_distance: float = 30.0
@export var hero_aggro_range: float = 260.0
@export var xp_orb_scene: PackedScene

var hp: float
var _cooldown: float = 0.0
var _target: Node2D = null


func _ready() -> void:
	add_to_group("enemies")
	hp = max_hp


## Called by the WaveManager to make later waves tougher.
func apply_scaling(health_mult: float, speed_mult: float) -> void:
	max_hp *= health_mult
	hp = max_hp
	speed *= speed_mult


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	_target = _choose_target()
	if _target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var dist := global_position.distance_to(_target.global_position)
	var reach := attack_distance + _target_radius(_target)
	if dist > reach:
		velocity = global_position.direction_to(_target.global_position) * speed
	else:
		velocity = Vector2.ZERO
		if _cooldown <= 0.0 and _target.has_method("take_damage"):
			_cooldown = attack_cooldown
			_target.take_damage(damage)
	move_and_slide()


func _choose_target() -> Node2D:
	var hero := get_tree().get_first_node_in_group("hero") as Node2D
	if hero != null and global_position.distance_to(hero.global_position) <= hero_aggro_range:
		return hero
	# Otherwise go for the closest thing on the player's team nearby-ish:
	# prefer the base, but soldiers, workers, turrets on the way get hit.
	var best: Node2D = null
	var best_score := INF
	for n in get_tree().get_nodes_in_group("player_team"):
		var thing := n as Node2D
		if thing == null or thing == hero:
			continue
		var d := global_position.distance_to(thing.global_position)
		if thing.is_in_group("base"):
			d *= 0.6  # the base is the main goal
		if d < best_score:
			best_score = d
			best = thing
	return best if best != null else hero


func _target_radius(target: Node2D) -> float:
	if target.is_in_group("base"):
		return 40.0
	if target.is_in_group("buildings"):
		return 24.0
	return 8.0


func take_damage(amount: float) -> void:
	if hp <= 0.0:
		return
	hp -= amount
	if hp <= 0.0:
		_die()


func _die() -> void:
	if xp_orb_scene != null:
		var orb := xp_orb_scene.instantiate() as Node2D
		get_parent().add_child(orb)
		orb.global_position = global_position
	queue_free()
