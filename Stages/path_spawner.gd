extends Node2D

signal wave_finished

@onready var path = preload("res://Stages/enemy_a_on_path.tscn")
var left_enemies_spawn = 0
var left_enemies_alive = 0

func start_stage() -> void:
	if left_enemies_spawn > 0 or left_enemies_alive > 0:
		return

	Game.current_wave += 1
	left_enemies_spawn = Game.current_wave * 3
	
	for tower in $"../Towers".get_children():
		tower.reset_reload()
		
	$Timer.start()

func _on_timer_timeout():
	var tempPath = path.instantiate()
	tempPath.tree_exited.connect(on_enemy_removed)

	left_enemies_spawn -= 1
	left_enemies_alive += 1
	add_child(tempPath)

	if left_enemies_spawn == 0:
		$Timer.stop()

func on_enemy_removed():
	left_enemies_alive -= 1

	if left_enemies_spawn == 0 and left_enemies_alive == 0:
		wave_finished.emit()
