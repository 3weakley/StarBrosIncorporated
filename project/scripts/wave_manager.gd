extends Node
## Starts waves from a list of WaveData resources as the run timer goes up.
## Enemies appear at spawn points (Marker2D nodes in the "spawn_points" group),
## so waves can pressure different sides of the map.

signal wave_started(index: int, wave: WaveData)
signal all_waves_spawned

@export var waves: Array[WaveData] = []
@export var default_enemy_scene: PackedScene
## Where spawned enemies are added (usually the "Units" node in main).
@export var spawn_parent: Node

var time: float = 0.0
var running: bool = true

# Waves that have started but still have enemies left to spawn.
var _active: Array[Dictionary] = []
var _next_wave: int = 0
var _spawn_points: Array[Node2D] = []


func _ready() -> void:
	waves.sort_custom(func(a: WaveData, b: WaveData) -> bool: return a.start_time < b.start_time)
	for n in get_tree().get_nodes_in_group("spawn_points"):
		_spawn_points.append(n as Node2D)
	if _spawn_points.is_empty():
		push_warning("WaveManager: no spawn points found (add Marker2D nodes to the 'spawn_points' group).")


func _process(delta: float) -> void:
	if not running:
		return
	time += delta
	GameState.run_time = time

	# Start every wave whose time has come.
	while _next_wave < waves.size() and waves[_next_wave].start_time <= time:
		_start_wave(_next_wave)
		_next_wave += 1

	# Spawn enemies for waves that are in progress.
	for job in _active:
		job.timer -= delta
		while job.left > 0 and job.timer <= 0.0:
			_spawn_enemy(job)
			job.left -= 1
			job.timer += job.wave.spawn_interval
	_active = _active.filter(func(job: Dictionary) -> bool: return job.left > 0)

	if _next_wave >= waves.size() and _active.is_empty():
		running = false
		all_waves_spawned.emit()


func _start_wave(index: int) -> void:
	var wave := waves[index]
	_active.append({"wave": wave, "left": wave.count, "timer": 0.0, "spawned": 0})
	wave_started.emit(index, wave)


func _spawn_enemy(job: Dictionary) -> void:
	var wave: WaveData = job.wave
	var scene: PackedScene = wave.enemy_scene if wave.enemy_scene != null else default_enemy_scene
	if scene == null or _spawn_points.is_empty():
		job.left = 0
		return

	# Pick a spawn point: from the wave's list, cycling through it, or any point.
	var point: Node2D
	if wave.spawn_points.is_empty():
		point = _spawn_points.pick_random()
	else:
		var idx: int = wave.spawn_points[job.spawned % wave.spawn_points.size()]
		point = _spawn_points[clampi(idx, 0, _spawn_points.size() - 1)]
	job.spawned += 1

	var enemy := scene.instantiate() as Node2D
	var parent: Node = spawn_parent if spawn_parent != null else get_tree().current_scene
	parent.add_child(enemy)
	enemy.global_position = point.global_position + Vector2(randf_range(-60, 60), randf_range(-60, 60))
	if enemy.has_method("apply_scaling"):
		enemy.apply_scaling(wave.health_mult, wave.speed_mult)


func enemies_alive() -> int:
	return get_tree().get_nodes_in_group("enemies").size()
