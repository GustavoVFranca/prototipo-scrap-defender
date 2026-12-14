extends Node

const DEFAULT_COINS = 50
var base_coins = DEFAULT_COINS
var base_health
var max_health = 20
var current_wave = 0

var skill_points = 3

var upgrade_levels = {}

func start_run():
	max_health = 20 + int(get_upgrade_bonus(preload("res://Upgrades/base_health.tres")))
	base_health = max_health
	base_coins = 50 + int(get_upgrade_bonus(preload("res://Upgrades/starting_coins.tres")))
	current_wave = 0
	Engine.time_scale = 1.0

func give_kill_reward(drop: int):
	base_coins += drop + int(get_upgrade_bonus(preload("res://Upgrades/enemy_drop.tres")))
	
func discount(price: int, upgrade: UpgradeData):
	return roundi(price * (1 - get_upgrade_bonus(upgrade) / 100.0))

func get_upgrade_bonus(upgrade: UpgradeData) -> float:
	var level: int = upgrade_levels.get(upgrade.id, 0)

	if level == 0:
		return 0.0

	return upgrade.levels[level - 1].bonus
	
func _process(delta):
	if max_health <= 0:
		get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
	if current_wave == 11:
		pass
