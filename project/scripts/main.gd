extends Node2D
## The main game scene. Connects everything together:
## building placement, selecting buildings, win/lose, restart.

@export var barracks_scene: PackedScene
@export var turret_scene: PackedScene
@export var barracks_cost: int = 60
@export var turret_cost: int = 40
@export var build_radius_from_base: float = 520.0  # how far from the base you may build
@export var map_half_size: float = 1600.0

var placing: PackedScene = null   # building we are about to place (null = not building)
var placing_cost: int = 0
var selected_building: Node = null
var game_over: bool = false
var waves_done: bool = false

@onready var units: Node2D = $Units
@onready var buildings: Node2D = $Buildings
@onready var base: StaticBody2D = $Buildings/Base
@onready var hero: CharacterBody2D = $Units/Hero
@onready var waves: Node = $WaveManager
@onready var hud: CanvasLayer = $HUD
@onready var ghost: Node2D = $BuildGhost


func _ready() -> void:
	GameState.reset()
	get_tree().paused = false
	waves.spawn_parent = units
	waves.wave_started.connect(_on_wave_started)
	waves.all_waves_spawned.connect(func() -> void: waves_done = true)
	hero.health_changed.connect(hud.set_hero_hp)
	hero.died.connect(_on_defeat)
	base.destroyed.connect(_on_defeat)
	hud.set_hero_hp(hero.hp, hero.max_hp)
	hud.set_base_hp(base.hp, base.max_hp)
	base.set_selected(true)
	selected_building = base
	ghost.visible = false
	GameState.message.emit("Welcome! Q = worker (Base selected), B = Barracks, T = Turret")


func _process(_delta: float) -> void:
	hud.set_base_hp(base.hp, base.max_hp)
	if placing != null:
		ghost.global_position = get_global_mouse_position()
		ghost.modulate = Color(0.4, 1, 0.4, 0.6) if _can_place_here(ghost.global_position) else Color(1, 0.3, 0.3, 0.6)
	# Win: every wave has spawned and no enemies are left.
	if waves_done and not game_over and waves.enemies_alive() == 0:
		_end_game(true)


func _unhandled_input(event: InputEvent) -> void:
	if game_over:
		if event.is_action_pressed("restart"):
			get_tree().paused = false
			get_tree().reload_current_scene()
		return

	if event.is_action_pressed("toggle_stance"):
		GameState.army_follows_hero = not GameState.army_follows_hero
		GameState.message.emit("Army follows the hero" if GameState.army_follows_hero else "Army guards the base")

	# Start placing a building.
	if event.is_action_pressed("build_barracks"):
		_start_placing(barracks_scene, barracks_cost)
	elif event.is_action_pressed("build_turret"):
		_start_placing(turret_scene, turret_cost)
	elif event.is_action_pressed("cancel") and placing != null:
		_stop_placing()

	# Left click: place a building, or select one.
	elif event.is_action_pressed("select"):
		var mouse := get_global_mouse_position()
		if placing != null:
			_try_place(mouse)
		else:
			_select_at(mouse)


# ---------------- Building ----------------

func _start_placing(scene: PackedScene, cost: int) -> void:
	if scene == null:
		return
	if not GameState.can_afford(cost):
		GameState.message.emit("Not enough minerals (need %d)" % cost)
		return
	placing = scene
	placing_cost = cost
	ghost.visible = true


func _stop_placing() -> void:
	placing = null
	ghost.visible = false


func _can_place_here(pos: Vector2) -> bool:
	if base.global_position.distance_to(pos) > build_radius_from_base:
		return false
	if absf(pos.x) > map_half_size - 40.0 or absf(pos.y) > map_half_size - 40.0:
		return false
	for b in get_tree().get_nodes_in_group("buildings"):
		if (b as Node2D).global_position.distance_to(pos) < 90.0:
			return false
	for n in get_tree().get_nodes_in_group("resource_nodes"):
		if (n as Node2D).global_position.distance_to(pos) < 80.0:
			return false
	return true


func _try_place(pos: Vector2) -> void:
	if not _can_place_here(pos):
		GameState.message.emit("Can't build here (stay near the base, away from other things)")
		return
	if not GameState.spend(placing_cost):
		GameState.message.emit("Not enough minerals")
		_stop_placing()
		return
	var b := placing.instantiate() as Node2D
	buildings.add_child(b)
	b.global_position = pos
	_stop_placing()


func _select_at(pos: Vector2) -> void:
	var found: Node = null
	for b in get_tree().get_nodes_in_group("buildings"):
		if b.has_method("contains_point") and b.contains_point(pos):
			found = b
			break
	if selected_building != null and is_instance_valid(selected_building):
		selected_building.set_selected(false)
	selected_building = found
	if found != null:
		found.set_selected(true)
		GameState.message.emit("Selected " + found.building_name)


# ---------------- Waves, win and lose ----------------

func _on_wave_started(index: int, wave: WaveData) -> void:
	hud.show_wave(index, wave)


func _on_defeat() -> void:
	if not game_over:
		_end_game(false)


func _end_game(won: bool) -> void:
	game_over = true
	hud.show_end(won)
	get_tree().paused = true


func _draw() -> void:
	# Placeholder ground: dark background, grid lines, and the map border.
	var half := map_half_size
	draw_rect(Rect2(-half, -half, half * 2.0, half * 2.0), Color(0.12, 0.16, 0.12))
	var step := 100.0
	var x := -half
	while x <= half:
		draw_line(Vector2(x, -half), Vector2(x, half), Color(1, 1, 1, 0.04))
		draw_line(Vector2(-half, x), Vector2(half, x), Color(1, 1, 1, 0.04))
		x += step
	draw_rect(Rect2(-half, -half, half * 2.0, half * 2.0), Color(0.5, 0.5, 0.5), false, 6.0)
	# Build area around the base.
	draw_arc(base.global_position, build_radius_from_base, 0.0, TAU, 64, Color(0.3, 0.8, 1.0, 0.08), 3.0)
