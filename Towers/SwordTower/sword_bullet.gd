extends CharacterBody2D

var target_node: Node2D
var speed = 800
var hit_enemies = []
var bulletDamage
var armor_pierce = 0.0
var ricochet = 0
@onready var sword = $Sword

func _ready():
	collision_mask = 0
	
func _physics_process(_delta):
	if not is_instance_valid(target_node):
		queue_free()
		return

	var dir = global_position.direction_to(target_node.global_position)
	velocity = dir * speed
	sword.frame = posmod(int(round(dir.angle() / (TAU / 16.0))), 16)
	move_and_slide()

	for body in $Area2D.get_overlapping_bodies():
		_on_area_2d_body_entered(body)

func _on_area_2d_body_entered(body):
	if is_queued_for_deletion() or body in hit_enemies or not body.is_in_group("enemies"):
		return

	body.take_damage(bulletDamage, armor_pierce)
	hit_enemies.append(body)

	if ricochet > 0:
		ricochet -= 1
		target_node = find_next_enemy()
	else:
		queue_free()

func find_next_enemy():
	var closest = null
	var closest_distance = 300.0

	for enemy in get_tree().get_nodes_in_group("enemies"):
		var distance = global_position.distance_to(enemy.global_position)
		if enemy not in hit_enemies and distance < closest_distance:
			closest_distance = distance
			closest = enemy.get_parent()

	return closest
