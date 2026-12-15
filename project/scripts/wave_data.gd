class_name WaveData
extends Resource
## One wave of enemies, saved as a .tres file in resources/waves/.

## Name shown on the HUD when the wave starts.
@export var wave_name: String = "Wave"
## Seconds after the run starts when this wave begins.
@export var start_time: float = 30.0
## How many enemies this wave spawns in total.
@export var count: int = 6
## Seconds between each enemy spawn.
@export var spawn_interval: float = 0.8
## Which spawn points to use (0 = first Marker2D, 1 = second...).
## Leave empty to use ALL spawn points.
@export var spawn_points: Array[int] = []
## Leave empty to use the WaveManager's default enemy.
@export var enemy_scene: PackedScene
## Enemy strength for this wave (1.0 = normal).
@export var health_mult: float = 1.0
@export var speed_mult: float = 1.0
