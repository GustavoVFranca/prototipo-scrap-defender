extends Node

const DEFAULT_COINS = 50
var base_coins = DEFAULT_COINS
var base_health = 20 
var current_wave = 0

var skill_points = 3

var upgrade_levels = {}

func get_upgrade_bonus(upgrade: UpgradeData) -> float:
	var level: int = upgrade_levels.get(upgrade.id, 0)

	if level == 0:
		return 0.0

	return upgrade.levels[level - 1].bonus
	
func _process(delta):
	if base_health <= 0:
		get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
	if current_wave == 11:
		pass
