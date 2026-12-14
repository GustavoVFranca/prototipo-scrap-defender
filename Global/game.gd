extends Node

signal run_won
signal run_lost

const DEFAULT_COINS = 80
const DEFAULT_base_health = 20
const THREE_STAR_TIME = 320.0
const TWO_STAR_TIME = 420.0

var base_coins = DEFAULT_COINS
var base_health = DEFAULT_base_health
var max_base_health = DEFAULT_base_health
var current_wave = 0
var skill_points = 8
var upgrade_levels = {}
var run_over = false
var last_waves = 0
var last_earned = 0
var run_time = 0.0
var damage_taken = 0
var last_stars = 0

func start_run():
	run_time = 0.0
	damage_taken = 0
	max_base_health = DEFAULT_base_health + int(get_upgrade_bonus(preload("res://Upgrades/base_health.tres")))
	base_health = max_base_health
	base_coins = DEFAULT_COINS + int(get_upgrade_bonus(preload("res://Upgrades/starting_coins.tres")))
	current_wave = 0
	run_over = false
	Engine.time_scale = 1.0

func win():
	if run_over or base_health <= 0:
		return
	run_over = true
	last_stars = calculate_stars() 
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

func _process(delta):
	if run_over:
		return

	if base_health <= 0:
		run_over = true
		run_lost.emit()
		return

	run_time += delta
		
func calculate_stars() -> int:
	if damage_taken == 0 and run_time <= THREE_STAR_TIME:
		return 3

	if run_time <= TWO_STAR_TIME:
		return 2

	return 1
