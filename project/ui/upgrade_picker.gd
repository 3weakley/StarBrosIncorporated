extends CanvasLayer
## Level-up screen: pauses the game and shows 3 random upgrade choices.
## process_mode is WHEN_PAUSED so its buttons still work while paused.

signal picked(upgrade: UpgradeData)

@export var upgrades: Array[UpgradeData] = []

var _choices: Array[UpgradeData] = []
var _pending: int = 0  # level-ups waiting to be picked (if you level twice fast)

@onready var buttons: Array[Button] = [$Panel/VBox/Choice1, $Panel/VBox/Choice2, $Panel/VBox/Choice3]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	visible = false
	GameState.level_up.connect(_on_level_up)
	for i in buttons.size():
		buttons[i].pressed.connect(_on_choice_pressed.bind(i))


func _on_level_up(_level: int) -> void:
	_pending += 1
	if not visible:
		_show_choices()


func _show_choices() -> void:
	var pool: Array[UpgradeData] = []
	for u in upgrades:
		if u != null and GameState.stacks_of(u) < u.max_stacks:
			pool.append(u)
	if pool.is_empty():
		_pending = 0
		return
	pool.shuffle()
	_choices = pool.slice(0, mini(3, pool.size()))

	for i in buttons.size():
		if i < _choices.size():
			var u := _choices[i]
			buttons[i].visible = true
			buttons[i].text = "%d. %s\n%s" % [i + 1, u.title, u.description]
		else:
			buttons[i].visible = false
	visible = true
	get_tree().paused = true
	buttons[0].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	for i in 3:
		if event is InputEventKey and event.pressed and not event.echo:
			var key := (event as InputEventKey).physical_keycode
			if key == KEY_1 + i or key == KEY_KP_1 + i:
				_on_choice_pressed(i)
				get_viewport().set_input_as_handled()


func _on_choice_pressed(index: int) -> void:
	if index >= _choices.size():
		return
	var upgrade := _choices[index]
	GameState.apply_upgrade(upgrade)
	picked.emit(upgrade)
	_pending -= 1
	if _pending > 0:
		_show_choices()  # another level-up is waiting
	else:
		visible = false
		get_tree().paused = false
