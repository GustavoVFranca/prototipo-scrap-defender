extends Node

var base_gold = 100 
var base_health = 20 
var current_wave = 0

#variaveis da skill tree

var upgrade_base_gold = {"vallue": 0,"unlocked": false}
var upgrade_base_health = {"vallue": 0,"unlocked": false}

var discount_on_towers = {"vallue": 0,"unlocked": false}
var discount_on_upgrades = {"vallue": 0,"unlocked": false}

var upgrade_gold_drops = {"vallue": 0,"unlocked": false}

#upgrades das torres base
var upgrade_default_attackspeed = {"vallue": 0,"unlocked": false}
var upgrade_default_range = {"vallue": 0,"unlocked": false} 
var upgrade_default_damage = {"vallue": 0,"unlocked": false}

func _process(delta):
	if base_health <= 0:
		get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
	if current_wave == 11:
		pass
	
