extends Panel

@onready var tower = preload("res://RedBulletTower/red_tower.tscn")

const RedTower = preload("res://RedBulletTower/red_tower.gd")
const COST = RedTower.BUILD_COST
const BUILDABLE_TILE = Vector2i(20, 0)
const UI_LIMIT_X = 1620


func _get_tile_coords(pos: Vector2) -> Vector2i:
	var ground = get_tree().get_root().get_node("MainOf/Ground")
	var tile = ground.local_to_map(ground.to_local(pos))
	return ground.get_cell_atlas_coords(tile)
		
func _on_gui_input(event: InputEvent):
	if Game.gold < COST:
		return

	# CLICOU COM O MOUSE
	if event is InputEventMouseButton and event.button_mask == 1:
		if get_child_count() > 1:
			return
		var ghost = tower.instantiate()
		add_child(ghost)
		ghost.process_mode = Node.PROCESS_MODE_DISABLED
		ghost.global_position = event.global_position

	# ARRASTANDO O MOUSE
	elif event is InputEventMouseMotion and event.button_mask == 1:
		if get_child_count() > 1:
			var ghost = get_child(1)
			ghost.global_position = event.global_position

			var targets = ghost.get_node("TowerDetector").get_overlapping_bodies()
			var tile_ok = _get_tile_coords(event.global_position) == BUILDABLE_TILE
			var pode = tile_ok and targets.size() == 0 and event.global_position.x < UI_LIMIT_X

			if pode:
				ghost.get_node("Area").modulate = Color(0, 1, 0, 0.3)
			else:
				ghost.get_node("Area").modulate = Color(1, 0, 0, 0.3)

	# SOLTOU O MOUSE
	elif event is InputEventMouseButton and event.button_mask == 0:
		if get_child_count() > 1:
			var ghost = get_child(1)
			var targets = ghost.get_node("TowerDetector").get_overlapping_bodies()
			var tile_ok = _get_tile_coords(event.global_position) == BUILDABLE_TILE
			var pode = tile_ok and targets.size() == 0 and event.global_position.x < UI_LIMIT_X

			if pode:
				var nova = tower.instantiate()
				get_tree().get_root().get_node("MainOf/Towers").add_child(nova)
				
				var ui = get_node("/root/MainOf/UI")
				nova.selecionada.connect(ui.selecionar_torre)

				nova.global_position = event.global_position
				nova.get_node("Area").hide()
				Game.gold -= COST

			ghost.queue_free()
