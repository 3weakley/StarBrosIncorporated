extends Area2D
## XP orb dropped by dead enemies. Flies to the hero when close,
## and gives XP when collected.

@export var xp_value: int = 1
@export var pickup_radius: float = 90.0
@export var fly_speed: float = 420.0
@export var collect_distance: float = 16.0

var _hero: Node2D = null


func _ready() -> void:
	add_to_group("xp_orbs")


func _physics_process(delta: float) -> void:
	if _hero == null or not is_instance_valid(_hero):
		_hero = get_tree().get_first_node_in_group("hero") as Node2D
		if _hero == null:
			return
	var dist := global_position.distance_to(_hero.global_position)
	if dist <= pickup_radius * GameState.pickup_radius_mult:
		global_position = global_position.move_toward(_hero.global_position, fly_speed * delta)
		if dist <= collect_distance:
			GameState.add_xp(xp_value)
			queue_free()
