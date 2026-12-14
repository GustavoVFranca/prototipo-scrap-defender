extends CharacterBody2D

const EXPLOSION = preload("res://Towers/CanonTower/explosion.tscn")
var target_node: Node2D
var speed = 500.0
var bulletDamage = 10
var explosion_radius = 70.0
var crater_slow = 1.0
var crater_duration = 0.0

var exploded = false

func _ready():
	collision_mask = 0

func _physics_process(delta):
	if exploded:
		return

	if not is_instance_valid(target_node):
		queue_free()
		return

	var dir = global_position.direction_to(target_node.global_position)
	velocity = dir * speed
	move_and_slide()

	if global_position.distance_to(target_node.global_position) < 15:
		explode()

func explode():
	if exploded:
		return

	exploded = true

	var effect = EXPLOSION.instantiate()
	get_tree().current_scene.add_child(effect)
	effect.global_position = global_position

	await get_tree().create_timer(0.20).timeout

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if global_position.distance_to(enemy.global_position) <= explosion_radius:
			enemy.take_damage(bulletDamage)

	if crater_duration > 0:
		var crater = preload("res://Towers/CanonTower/slow_area.tscn").instantiate()
		crater.slow_multiplier = crater_slow
		crater.duration = crater_duration
		crater.radius = explosion_radius

		get_tree().current_scene.add_child(crater)
		crater.global_position = global_position

	queue_free()
