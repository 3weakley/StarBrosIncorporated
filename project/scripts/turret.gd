extends StaticBody2D
## A defensive building. Automatically shoots the nearest enemy in range.
## Protects mineral patches and the base while the hero is somewhere else.

signal destroyed

@export var max_hp: float = 250.0
@export var damage: float = 12.0
@export var attack_range: float = 280.0
@export var attack_cooldown: float = 0.6

var hp: float
var _cooldown: float = 0.0
var _shot_flash: float = 0.0
var _shot_target: Vector2 = Vector2.ZERO

@onready var body: Polygon2D = $Body


func _ready() -> void:
	hp = max_hp
	add_to_group("buildings")
	add_to_group("player_team")


func _process(delta: float) -> void:
	_cooldown -= delta
	if _cooldown <= 0.0:
		var enemy := _nearest_enemy()
		if enemy != null:
			_cooldown = attack_cooldown
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage * GameState.unit_damage_mult)
			_shot_target = to_local(enemy.global_position)
			_shot_flash = 0.08
	if _shot_flash > 0.0:
		_shot_flash -= delta
		queue_redraw()


func _nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_dist := attack_range
	for n in get_tree().get_nodes_in_group("enemies"):
		var enemy := n as Node2D
		var d := global_position.distance_to(enemy.global_position)
		if d < best_dist:
			best_dist = d
			best = enemy
	return best


func take_damage(amount: float) -> void:
	hp -= amount
	queue_redraw()
	if hp <= 0.0:
		destroyed.emit()
		queue_free()


func _draw() -> void:
	draw_arc(Vector2.ZERO, attack_range, 0.0, TAU, 48, Color(1, 1, 1, 0.05), 2.0)
	if hp < max_hp:
		var w := 50.0
		draw_rect(Rect2(-w / 2.0, -40.0, w, 5.0), Color(0.2, 0, 0))
		draw_rect(Rect2(-w / 2.0, -40.0, w * maxf(hp, 0.0) / max_hp, 5.0), Color(0.2, 0.9, 0.3))
	if _shot_flash > 0.0:
		draw_line(Vector2.ZERO, _shot_target, Color(1.0, 0.7, 0.3), 2.0)
