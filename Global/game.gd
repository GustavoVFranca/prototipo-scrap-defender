extends Node

var gold = 100
var health = 10
var current_wave = 0

func _process(delta):
	if health <= 0:
		get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
	if current_wave == 11:
		pass
	
