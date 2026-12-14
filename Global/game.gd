extends Node

signal run_won
signal run_lost

const DEFAULT_COINS = 50
const DEFAULT_HEALTH = 20

var base_coins = DEFAULT_COINS
var base_health = DEFAULT_HEALTH
var max_health = DEFAULT_HEALTH
var current_wave = 0
var skill_points = 3
var upgrade_levels = {}
var run_over = false
var last_waves = 0
var last_earned = 0

func start_run():
	max_health = DEFAULT_HEALTH + int(get_upgrade_bonus(preload("res://Upgrades/base_health.tres")))
	base_health = max_health
	base_coins = DEFAULT_COINS + int(get_upgrade_bonus(preload("res://Upgrades/starting_coins.tres")))
	current_wave = 0
	run_over = false
	Engine.time_scale = 1.0

func win():
	if run_over:
		return
	run_over = true
	run_won.emit()

func kill_reward(drop: int):
	base_coins += drop + int(get_upgrade_bonus(preload("res://Upgrades/enemy_drop.tres")))

func discount(price: int, upgrade: UpgradeData):
	return roundi(price * (1 - get_upgrade_bonus(upgrade) / 100.0))

func get_upgrade_bonus(upgrade: UpgradeData) -> float:
	var level: int = upgrade_levels.get(upgrade.id, 0)
	if level == 0:
		return 0.0
	return upgrade.levels[level - 1].bonus

func _process(_delta):
	if not run_over and base_health <= 0:
		run_over = true
		run_lost.emit()
