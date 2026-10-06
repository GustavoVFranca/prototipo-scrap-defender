extends CharacterBody2D

@export var speed = 500;
var Health = 10

func _process(delta):
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
		
	get_parent().set_progress(get_parent().get_progress() + speed*delta)
	if get_parent().get_progress_ratio() == 1:
		queue_free()
	if Health <= 0:
		get_parent().get_parent().queue_free()
