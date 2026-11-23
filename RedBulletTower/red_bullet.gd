extends CharacterBody2D

var target_node: Node2D
var speed = 3000

var bulletDamage

func _physics_process(_delta):
	if not is_instance_valid(target_node):
		queue_free() 
		return

	var target_pos = target_node.global_position
	velocity = global_position.direction_to(target_pos) * speed
	look_at(target_pos)
	move_and_slide()
	
func _on_area_2d_body_entered(body):
	if body.is_in_group("enemies"):
		body.Health -= bulletDamage
		queue_free()
	
	
