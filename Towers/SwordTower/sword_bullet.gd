extends CharacterBody2D

var target_node: Node2D
var speed = 800

var bulletDamage
var armor_pierce = 0.0
@onready var sword = $Sword

func _physics_process(_delta):
	if not is_instance_valid(target_node):
		queue_free()
		return

	var dir = global_position.direction_to(target_node.global_position)
	velocity = dir * speed
	sword.frame = posmod(int(round(dir.angle() / (TAU / 16.0))), 16)
	move_and_slide()

func _on_area_2d_body_entered(body):
	if body.is_in_group("enemies"):
		body.take_damage(bulletDamage, armor_pierce)
		queue_free()
