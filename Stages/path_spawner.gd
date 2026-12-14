extends Node2D

signal wave_finished

const Soldier = preload("res://Mobs/Soldier.tscn")
const VeteranSoldier = preload("res://Mobs/VeteranSoldier.tscn")
const RealGuard = preload("res://Mobs/RealGuard.tscn")

var current_wave_blocks = []
var left_enemies_spawn = 0
var left_enemies_alive = 0
var block_index = 0
var times_spawned = 0
var wave_running = false

# waves

const WAVES = [
	#wave 1
	[{"top": Soldier, "bottom": Soldier, "times": 2}],
	#wave 2
	[{"top": Soldier, "bottom": Soldier, "times": 4}],
	#wave 3
	[{"top": Soldier, "bottom": Soldier, "times": 5},
	{"top": VeteranSoldier, "bottom": null, "times": 1}],
	#wave 4
	[{"top": VeteranSoldier, "bottom": VeteranSoldier, "times": 2},
	{"top": Soldier, "bottom": Soldier, "times": 3}],
	#wave 5
	[{"top": VeteranSoldier, "bottom": VeteranSoldier, "times": 4}, 
	{"top": Soldier, "bottom": Soldier, "times": 2}],
	#wave 6
	[{"top": VeteranSoldier, "bottom": VeteranSoldier, "times": 6}, 
	{"top": Soldier, "bottom": Soldier, "times": 2}],
	#wave 7
	[{"top": null, "bottom": RealGuard, "times": 1},
	{"top": VeteranSoldier, "bottom": VeteranSoldier, "times": 2}, 
	{"top": Soldier, "bottom": Soldier, "times": 3}],
	#wave 8
	[{"top": RealGuard, "bottom": RealGuard, "times": 1},
	{"top": VeteranSoldier, "bottom": VeteranSoldier, "times": 3}, 
	{"top": Soldier, "bottom": Soldier, "times": 3}],
	#wave9
	[{"top": RealGuard, "bottom": RealGuard, "times": 2},
	{"top": VeteranSoldier, "bottom": VeteranSoldier, "times": 1}, 
	{"top": Soldier, "bottom": Soldier, "times": 2}],
	#wave 10
	[{"top": RealGuard, "bottom": RealGuard, "times": 3},
	{"top": VeteranSoldier, "bottom": VeteranSoldier, "times": 1}, 
	{"top": Soldier, "bottom": Soldier, "times": 3}],
	# wave 11
	[{"top": RealGuard, "bottom": RealGuard, "times": 4},
	{"top": VeteranSoldier, "bottom": VeteranSoldier, "times": 2},
	{"top": Soldier, "bottom": Soldier, "times": 2}],
	#wave 12
	[{"top": RealGuard, "bottom": RealGuard, "times": 4},
	{"top": VeteranSoldier, "bottom": VeteranSoldier, "times": 3},
	{"top": Soldier, "bottom": Soldier, "times": 3}]
	]

@onready var top_path: Path2D = $"../level2/TopPath"
@onready var bottom_path: Path2D = $"../level2/BottomPath"


func start_stage() -> void:
	if wave_running or Game.current_wave >= WAVES.size():
		return

	current_wave_blocks = WAVES[Game.current_wave]
	Game.current_wave += 1

	block_index = 0
	times_spawned = 0
	wave_running = true
	
	for tower in $"../Towers".get_children():
			tower.reset_reload()
	$Timer.start()


func _on_timer_timeout() -> void:
	var block: Dictionary = current_wave_blocks[block_index]

	spawn_enemy(block["top"], top_path)
	spawn_enemy(block["bottom"], bottom_path)
	times_spawned += 1

	if times_spawned == block["times"]:
		block_index += 1
		times_spawned = 0
		
	if block_index == current_wave_blocks.size():
		$Timer.stop()
		check_wave_finished()
		

func spawn_enemy(enemy_scene: PackedScene, path: Path2D):
	if enemy_scene == null:
		return

	var follow := PathFollow2D.new()
	follow.loop = false
	follow.rotates = false
	follow.tree_exited.connect(on_enemy_removed)

	left_enemies_alive += 1
	path.add_child(follow)
	follow.add_child(enemy_scene.instantiate())
	
func on_enemy_removed() -> void:
	left_enemies_alive -= 1
	check_wave_finished()
	
func check_wave_finished():
	var all_blocks_spawned = block_index == current_wave_blocks.size()

	if wave_running and all_blocks_spawned and left_enemies_alive == 0:
		wave_running = false
		wave_finished.emit()
		if Game.current_wave >= WAVES.size():
			Game.win()
		
		var every = int(Game.get_upgrade_bonus(preload("res://Upgrades/health_regen.tres")))
		if every > 0 and Game.current_wave % every == 0:
			Game.base_health = mini(Game.base_health + 3, Game.max_base_health)
