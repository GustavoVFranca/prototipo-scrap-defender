extends Node

var gold = 100
var health = 100

func _process(delta):
	if health <= 0:
		get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
	
