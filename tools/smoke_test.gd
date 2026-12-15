extends SceneTree
## Temporary headless smoke test (not part of the game). A pretend player
## moves the hero toward the nearest XP orb, or circles the base.

var main: Node
var step: int = 0
var fails: int = 0
var picks: int = 0
var built: bool = false
var shots: int = 0

func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1

func count(group: String) -> int:
	return get_nodes_in_group(group).size()

func _drive_hero() -> void:
	var hero: Node2D = main.hero
	if not is_instance_valid(hero) or hero.hp <= 0.0:
		return
	var goal := Vector2.ZERO
	var best := INF
	for o in get_nodes_in_group("xp_orbs"):
		var d := hero.global_position.distance_to(o.global_position)
		if d < best:
			best = d
			goal = o.global_position
	if best > 700.0:
		var a: float = main.waves.time * 0.5
		goal = Vector2(cos(a), sin(a)) * 260.0
	var dir: Vector2 = hero.global_position.direction_to(goal)
	Input.action_release("move_left"); Input.action_release("move_right")
	Input.action_release("move_up"); Input.action_release("move_down")
	if dir.x < -0.3: Input.action_press("move_left")
	if dir.x > 0.3: Input.action_press("move_right")
	if dir.y < -0.3: Input.action_press("move_up")
	if dir.y > 0.3: Input.action_press("move_down")

func _process(_delta: float) -> bool:
	var gs := root.get_node("GameState")
	var t: float = main.waves.time
	_drive_hero()

	var picker = main.get_node("UpgradePicker")
	if paused and picker.visible and not main.game_over:
		if picks == 0:
			check(true, "level-up picker shown and game paused (level %d, t=%.0f)" % [gs.level, t])
		picker._on_choice_pressed(0)
		picks += 1
		if picks == 1:
			check(not paused, "picking an upgrade unpauses")

	if step == 0 and t > 3.0:
		step = 1
		check(count("spawn_points") == 8, "8 spawn points")
		check(count("resource_nodes") == 10, "10 resource nodes")
		check(count("workers") == 2, "2 starting workers")
	if step == 1 and t > 25.0:
		step = 2
		print("t=25 minerals=", gs.minerals, " enemies=", count("enemies"), " orbs=", count("xp_orbs"))
		check(gs.minerals != 60, "workers delivered minerals")
		check(count("enemies") > 0 or count("xp_orbs") > 0 or gs.xp > 0 or gs.level > 1, "wave 1 spawned enemies")
	if step == 2 and t > 30.0 and not built:
		built = true
		step = 3
		gs.add_minerals(500)
		main._start_placing(main.barracks_scene, main.barracks_cost)
		main._try_place(Vector2(150, 150))
		main._start_placing(main.turret_scene, main.turret_cost)
		main._try_place(Vector2(-150, 150))
		check(count("buildings") == 3, "barracks + turret placed (buildings=%d)" % count("buildings"))
		for b in get_nodes_in_group("buildings"):
			if "building_name" in b and b.building_name == "Barracks":
				b.queue_unit()
				b.queue_unit()
				b.queue_unit()
		main.base.queue_unit()
	if step == 3 and t > 50.0:
		step = 4
		print("t=50 soldiers=", count("soldiers"), " workers=", count("workers"))
		check(count("soldiers") >= 3, "barracks trained soldiers")
		check(count("workers") >= 3, "base trained a worker")
	if step == 4 and t > 150.0:
		step = 5
		print("t=150 enemies=", count("enemies"), " level=", gs.level, " picks=", picks, " soldiers=", count("soldiers"), " base hp=", main.base.hp, " hero hp=", main.hero.hp)
	if step == 5 and t > 400.0:
		step = 6
		print("t=400 enemies=", count("enemies"), " level=", gs.level, " picks=", picks, " soldiers=", count("soldiers"), " base hp=", main.base.hp, " hero hp=", main.hero.hp, " nodes left=", count("resource_nodes"), " minerals=", gs.minerals)
	if main.game_over or t > 800.0:
		print("END t=", t, " game_over=", main.game_over, " waves_done=", main.waves_done, " enemies=", count("enemies"), " level=", gs.level, " picks=", picks, " base hp=", main.base.hp, " hero hp=", main.hero.hp)
		check(picks > 0, "at least one level-up happened")
		print("FAILS=", fails)
		return true
	return false
