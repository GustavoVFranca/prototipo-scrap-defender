class_name Enemy
extends CharacterBody2D

const ROW_OFFSET = 0
const CLOCKWISE = true
const ANIM_FPS = 10.0

@export var speed: float = 100.0
var base_health: float = 10.0
var coin_drop = 1
var damage = 1
var armor = 0.0
var slow = 1.0

@onready var sprite: Sprite2D = find_children("*", "Sprite2D", false, false)[0]
var last_pos := Vector2.ZERO
var has_last := false
var anim_time := 0.0

func _process(delta):
	var follow = get_parent()
	follow.progress += speed * slow * delta

	if follow.progress_ratio >= 1.0:
		Game.base_health -= damage
		Game.damage_taken += damage
		die()
		return

	if base_health <= 0:
		Game.kill_reward(coin_drop)
		die()
		return

	update_sprite(delta)

func take_damage(amount: float, pierce: float = 0.0) -> void:
	var eff_armor = clampf(armor - pierce, 0.0, 0.9)
	base_health -= amount * (1.0 - eff_armor)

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

func die():
	get_parent().queue_free()
