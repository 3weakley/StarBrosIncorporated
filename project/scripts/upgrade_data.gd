class_name UpgradeData
extends Resource
## One level-up choice, saved as a .tres file in resources/upgrades/.
## Add new upgrades by duplicating a .tres file. Later, mods can add their own.

enum Stat {
	HERO_DAMAGE,     # amount 0.2 = +20% hero damage
	HERO_SPEED,
	HERO_RANGE,
	HERO_FIRE_RATE,
	HERO_MAX_HP,     # amount 20 = +20 max HP (and heal 20)
	UNIT_DAMAGE,     # soldiers and turrets
	WORKER_SPEED,
	XP_GAIN,
	PICKUP_RADIUS,
}

@export var title: String = "Upgrade"
@export_multiline var description: String = ""
@export var stat: Stat = Stat.HERO_DAMAGE
@export var amount: float = 0.2
@export var max_stacks: int = 5
