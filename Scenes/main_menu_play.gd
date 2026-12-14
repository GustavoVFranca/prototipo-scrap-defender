extends Button

func _on_pressed():
	Game.start_run()
	get_tree().change_scene_to_file("res://Scenes/main_of.tscn")
