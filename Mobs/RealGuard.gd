extends CharacterBody2D

const ROW_OFFSET = 0       
const CLOCKWISE = true    
const ANIM_FPS = 10.0

@export var speed: float = 120;
var Health = 30
var coin_drop = 5
var damage = 7

@onready var sprite = $RealGuardSprite
var last_pos := Vector2.ZERO
var has_last := false
var anim_time := 0.0
	
func _process(delta):
	get_parent().set_progress(get_parent().get_progress() + speed * delta)
	
		
	if get_parent().get_progress_ratio() == 1:
		Game.base_health -= damage
		death()
		
	if Health <= 0:
		Game.give_kill_reward(coin_drop)
		death()
	
	update_sprite(delta)
		
func update_sprite(delta: float) -> void:
	if not has_last:
		last_pos = global_position
		has_last = true
		return
	var dir = global_position - last_pos
	last_pos = global_position
	if dir.length() < 0.1:
		return
	var step = int(round(dir.angle() / (TAU / 8.0)))
	if not CLOCKWISE:
		step = -step
	var row = posmod(step + ROW_OFFSET, 8)
	anim_time += delta
	sprite.frame_coords = Vector2i(int(anim_time * ANIM_FPS) % 8, row)
	
func death():
	get_parent().queue_free()
