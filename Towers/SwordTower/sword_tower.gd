extends StaticBody2D

const RANGE_UP = preload("res://Upgrades/tower_range.tres")
const DAMAGE_UP = preload("res://Upgrades/tower_damage.tres")
const SPEED_UP = preload("res://Upgrades/tower_attack_speed.tres")
const DOUBLE_SHOT = preload("res://Upgrades/double_shot.tres")
const UP_DISCOUNT = preload("res://Upgrades/upgrade_discount.tres")

signal selecionada(torre)
var Bullet = preload("res://towers/SwordTower/sword_bullet.tscn")
var bulletDamage = 5
var currTargets = []
var curr
const BUILD_COST = 10
var towerVallue = BUILD_COST
var level_range = 0
var level_power = 0
var level_speed = 0
var armor_pierce = 0.0

var reload = 0
var range = 400

const RANGE_SCALE = 0.5
const DAMAGE_SCALE = 0.5
const SPEED_SCALE = 0.5

@onready var timer = get_node("Upgrade/ReloadBar/Timer")
@onready var head = $Head
var startShooting = false

func recalc():
	range = 400 + Game.get_upgrade_bonus(RANGE_UP) * RANGE_SCALE + 30 * level_range
	bulletDamage = 5 + roundi(Game.get_upgrade_bonus(DAMAGE_UP) * DAMAGE_SCALE) + level_power
	timer.wait_time = maxf(0.2, 2.0 - Game.get_upgrade_bonus(SPEED_UP) * SPEED_SCALE - 0.1 * level_speed)
	
func _ready():
	recalc()

func _process(delta):
	curr = find_target()
	if is_instance_valid(curr):
		aim_at(curr.global_position)
		
		if timer.is_stopped():
			Shoot()
			timer.start()
	else:
		for i in get_node("BulletContainer").get_child_count():
			get_node("BulletContainer").get_child(i).queue_free()
	Update_powers()
	
func find_target(): 
	var best = null
	for body in get_node("Tower").get_overlapping_bodies():
		if body.is_in_group("enemies"):
			var follow = body.get_parent()
			if best == null or follow.progress > best.progress:
				best = follow
	return best
		
func fire():
	if not is_instance_valid(curr):
		return
	var tempBullet = Bullet.instantiate()
	tempBullet.target_node = curr
	tempBullet.bulletDamage = bulletDamage
	get_node("BulletContainer").add_child(tempBullet)
	tempBullet.global_position = $Aim.global_position

func Shoot():
	fire()
	if randf() * 100.0 < Game.get_upgrade_bonus(DOUBLE_SHOT):
		await get_tree().create_timer(0.1).timeout
		fire()
		
func _on_tower_body_entered(body):
	if body.is_in_group("enemies"):
		var tempArray = []
		currTargets = get_node("Tower").get_overlapping_bodies()
		
		for i in currTargets:
			if i.is_in_group("enemies"):
				tempArray.append(i)
		var currTarget = null
		
		for i in tempArray:
			if currTarget == null:
				currTarget = i.get_node("../")
			else: 
				if i.get_parent().get_progress() > currTarget.get_progress():
					currTarget = i.get_node("../")
				
		curr = currTarget	
		
func _on_tower_body_exited(body):
	currTargets = get_node("Tower").get_overlapping_bodies()


func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		selecionada.emit(self)

func _on_timer_timeout():
	Shoot()
	
func reset_reload() -> void:
	timer.stop()
	
func sell_tower():
	Game.base_coins += towerVallue
	self.queue_free()
	
func upgrade_range():
	var cost = Game.discount(2, UP_DISCOUNT)
	if Game.base_coins >= cost:
		level_range += 1
		recalc()
		Game.base_coins -= cost
		towerVallue += cost

func upgrade_power():
	var cost = Game.discount(3, UP_DISCOUNT)
	if Game.base_coins >= cost:
		level_power += 1
		recalc()
		Game.base_coins -= cost
		towerVallue += cost

func upgrade_attack_speed():
	var cost = Game.discount(3, UP_DISCOUNT)
	if Game.base_coins >= cost and level_speed < 10:
		level_speed += 1
		recalc()
		Game.base_coins -= cost
		towerVallue += cost
		
func aim_at(target_pos: Vector2) -> void:
	var angle = (target_pos - global_position).angle()
	var row = posmod(int(round(angle / (TAU / 16.0))), 16)
	head.frame_coords = Vector2i(0, row)
	$Aim.position = Vector2.RIGHT.rotated(angle) * 40
		
func mostrar_alcance(mostrar: bool) -> void:
	$Tower/CollisionShape2D.visible = mostrar
	
func Update_powers():
	$Tower/CollisionShape2D.shape.radius = range
	
func _on_range_mouse_entered():
	get_node("Tower/CollisionShape2D").show()

func _on_range_mouse_exited():
	get_node("Tower/CollisionShape2D").hide()
