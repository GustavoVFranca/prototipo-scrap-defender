extends Node2D

signal wave_finished

const Soldier = preload("res://Mobs/Soldier.tscn")
const VeteranSoldier = preload("res://Mobs/VeteranSoldier.tscn")
const RealGuard = preload("res://Mobs/RealGuard.tscn")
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
	var path = get_tree().get_first_node_in_group("enemy_path")
	if path == null:
		push_error("Nenhum nó no grupo enemy_path")
		return

	var follow = PathFollow2D.new()
	follow.loop = false
	follow.rotates = false
	follow.tree_exited.connect(on_enemy_removed)

	left_enemies_spawn -= 1
	left_enemies_alive += 1
	path.add_child(follow)
	follow.add_child(RealGuard.instantiate())

	if left_enemies_spawn == 0:
		$Timer.stop()

func on_enemy_removed():
	left_enemies_alive -= 1

	if left_enemies_spawn == 0 and left_enemies_alive == 0:
		wave_finished.emit()
