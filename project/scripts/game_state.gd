extends Node
## AUTOLOAD (singleton) named "GameState".
## Holds everything that belongs to the whole run: the mineral bank,
## XP and level, run time, and the bonuses you pick on level-up.
## Any script can use it, e.g.  GameState.add_minerals(5)

signal minerals_changed(amount: int)
signal xp_changed(level: int, xp: int, xp_needed: int)
signal level_up(level: int)
signal message(text: String)  # short notices for the HUD

const STARTING_MINERALS := 60

var minerals: int = STARTING_MINERALS
var level: int = 1
var xp: int = 0
var run_time: float = 0.0

# ---- Bonuses from level-up upgrades (1.0 = normal) ----
var hero_damage_mult: float = 1.0
var hero_speed_mult: float = 1.0
var hero_range_mult: float = 1.0
var hero_fire_rate_mult: float = 1.0
var unit_damage_mult: float = 1.0
var worker_speed_mult: float = 1.0
var xp_gain_mult: float = 1.0
var pickup_radius_mult: float = 1.0

# ---- Army stance (F key) ----
var army_follows_hero: bool = true

# ---- How many times each upgrade was picked ----
var upgrade_stacks: Dictionary = {}


## Called by main.gd when a new run starts (also after pressing R).
func reset() -> void:
	minerals = STARTING_MINERALS
	level = 1
	xp = 0
	run_time = 0.0
	hero_damage_mult = 1.0
	hero_speed_mult = 1.0
	hero_range_mult = 1.0
	hero_fire_rate_mult = 1.0
	unit_damage_mult = 1.0
	worker_speed_mult = 1.0
	xp_gain_mult = 1.0
	pickup_radius_mult = 1.0
	army_follows_hero = true
	upgrade_stacks.clear()
	minerals_changed.emit(minerals)
	xp_changed.emit(level, xp, xp_needed())


# ---------------- Minerals ----------------

func add_minerals(amount: int) -> void:
	minerals += amount
	minerals_changed.emit(minerals)


func can_afford(cost: int) -> bool:
	return minerals >= cost


## Spends minerals if there are enough. Returns true if it worked.
func spend(cost: int) -> bool:
	if minerals < cost:
		return false
	minerals -= cost
	minerals_changed.emit(minerals)
	return true


# ---------------- XP and levels ----------------

func xp_needed() -> int:
	return 5 + level * 3  # each level needs a bit more XP


func add_xp(amount: int) -> void:
	xp += int(round(amount * xp_gain_mult))
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		level_up.emit(level)
	xp_changed.emit(level, xp, xp_needed())


# ---------------- Upgrades ----------------

func stacks_of(upgrade: UpgradeData) -> int:
	return int(upgrade_stacks.get(upgrade.title, 0))


func apply_upgrade(upgrade: UpgradeData) -> void:
	upgrade_stacks[upgrade.title] = stacks_of(upgrade) + 1
	match upgrade.stat:
		UpgradeData.Stat.HERO_DAMAGE:
			hero_damage_mult += upgrade.amount
		UpgradeData.Stat.HERO_SPEED:
			hero_speed_mult += upgrade.amount
		UpgradeData.Stat.HERO_RANGE:
			hero_range_mult += upgrade.amount
		UpgradeData.Stat.HERO_FIRE_RATE:
			hero_fire_rate_mult += upgrade.amount
		UpgradeData.Stat.HERO_MAX_HP:
			var hero := get_tree().get_first_node_in_group("hero")
			if hero != null and hero.has_method("increase_max_hp"):
				hero.increase_max_hp(upgrade.amount)
		UpgradeData.Stat.UNIT_DAMAGE:
			unit_damage_mult += upgrade.amount
		UpgradeData.Stat.WORKER_SPEED:
			worker_speed_mult += upgrade.amount
		UpgradeData.Stat.XP_GAIN:
			xp_gain_mult += upgrade.amount
		UpgradeData.Stat.PICKUP_RADIUS:
			pickup_radius_mult += upgrade.amount
