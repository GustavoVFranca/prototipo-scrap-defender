extends CharacterBody2D

@export var speed = 500;
var Health = 10

func _process(delta):
	get_parent().set_progress(get_parent().get_progress() + speed*delta)
		
	if get_parent().get_progress_ratio() == 1:
		Game.health -= 1
		death()
		
	if Health <= 0:
		Game.gold += 1
		death()
		
func death():
	get_parent().get_parent().queue_free()
