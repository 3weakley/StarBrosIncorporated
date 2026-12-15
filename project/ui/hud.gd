extends CanvasLayer
## Minimal HUD: minerals, timer, level + XP bar, hero and base HP,
## wave announcements, army stance and short messages.

var _message_timer: float = 0.0

@onready var minerals_label: Label = $Top/Minerals
@onready var timer_label: Label = $Top/Timer
@onready var level_label: Label = $Top/Level
@onready var xp_bar: ProgressBar = $Top/XPBar
@onready var hero_hp: ProgressBar = $Bottom/HeroHP
@onready var base_hp: ProgressBar = $Bottom/BaseHP
@onready var wave_label: Label = $WaveLabel
@onready var message_label: Label = $Message
@onready var stance_label: Label = $Bottom/Stance
@onready var end_panel: Control = $EndPanel
@onready var end_label: Label = $EndPanel/EndLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	end_panel.visible = false
	wave_label.text = ""
	message_label.text = ""
	GameState.minerals_changed.connect(_on_minerals)
	GameState.xp_changed.connect(_on_xp)
	GameState.message.connect(show_message)
	_on_minerals(GameState.minerals)
	_on_xp(GameState.level, GameState.xp, GameState.xp_needed())


func _process(delta: float) -> void:
	var t := int(GameState.run_time)
	timer_label.text = "Time %d:%02d" % [t / 60, t % 60]
	stance_label.text = "Army: Follow hero (F)" if GameState.army_follows_hero else "Army: Guard base (F)"
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			message_label.text = ""
			wave_label.text = ""


func _on_minerals(amount: int) -> void:
	minerals_label.text = "Minerals: %d" % amount


func _on_xp(level: int, xp: int, needed: int) -> void:
	level_label.text = "Level %d" % level
	xp_bar.max_value = needed
	xp_bar.value = xp


func set_hero_hp(hp: float, max_hp: float) -> void:
	hero_hp.max_value = max_hp
	hero_hp.value = maxf(hp, 0.0)


func set_base_hp(hp: float, max_hp: float) -> void:
	base_hp.max_value = max_hp
	base_hp.value = maxf(hp, 0.0)


func show_wave(index: int, wave: WaveData) -> void:
	wave_label.text = "Wave %d: %s" % [index + 1, wave.wave_name]
	_message_timer = 4.0


func show_message(text: String) -> void:
	message_label.text = text
	_message_timer = 3.0


func show_end(won: bool) -> void:
	end_panel.visible = true
	end_label.text = ("VICTORY!\nYou survived the waves." if won else "DEFEAT\nYour base or hero fell.") + "\n\nPress R to play again"
