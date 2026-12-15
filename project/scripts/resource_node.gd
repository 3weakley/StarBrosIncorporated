extends StaticBody2D
## A mineral patch. Workers take minerals from it until it runs out.

signal depleted

@export var amount: int = 500

@onready var body: Polygon2D = $Body


func _ready() -> void:
	add_to_group("resource_nodes")
	_update_look()


## Takes up to "requested" minerals and returns how many were actually taken.
func harvest(requested: int) -> int:
	var taken := mini(requested, amount)
	amount -= taken
	_update_look()
	if amount <= 0:
		depleted.emit()
		queue_free()
	return taken


func _update_look() -> void:
	# Shrinks as it gets mined, so you can see what's left.
	var ratio := clampf(float(amount) / 500.0, 0.35, 1.0)
	body.scale = Vector2(ratio, ratio)
