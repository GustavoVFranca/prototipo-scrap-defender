extends Panel

@onready var tower = preload("res://Towers/red_tower.tscn")
var currTile

func _on_gui_input(event: InputEvent) -> void:
	var tempTower = tower.instantiate()
	if event is InputEventMouseButton and event.button_mask == 1:
		#left click down
		add_child(tempTower)
		tempTower.process_mode = Node.PROCESS_MODE_DISABLED
		
	elif event is InputEventMouseMotion and event.button_mask == 1:
		#left click down drag
		if get_child_count() > 1:
			get_child(1).global_position = event.global_position
			
			var mapPath = get_tree().get_root().get_node("Main/Ground")
			var tile = mapPath.local_to_map(get_global_mouse_position())
			
			currTile = mapPath.get_cell_atlas_coords(tile)
			if currTile == Vector2i(9,2):	
				get_child(1).get_node("Area").modulate = Color(0,255, 0, 0.3)
			else:
				get_child(1).get_node("Area").modulate = Color(255,255,255, 0.3)
	elif event is InputEventMouseButton and event.button_mask == 0:
		#left click up
		if event.global_position.x >= 2945:
			if get_child_count() > 1:
				get_child(1).queue_free()
		else:
			if get_child_count() > 1:
				get_child(1).queue_free()
			if currTile == Vector2i(9,2):
				var path = get_tree().get_root().get_node("Main/Towers")
				
				path.add_child(tempTower)
				tempTower.global_position = event.global_position
				tempTower.get_node("Area").hide()
			
	else: 
		if get_child_count() > 1:
			get_child(1).queue_free() 
		
