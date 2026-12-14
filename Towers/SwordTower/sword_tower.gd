extends StaticBody2D

const RANGE_UP = preload("res://Upgrades/tower_range.tres")
const DAMAGE_UP = preload("res://Upgrades/tower_damage.tres")
const SPEED_UP = preload("res://Upgrades/tower_attack_speed.tres")
const DOUBLE_SHOT = preload("res://Upgrades/double_shot.tres")
const UP_DISCOUNT = preload("res://Upgrades/upgrade_discount.tres")

signal selecionada(torre)
signal upgrades_changed(torre)

var Bullet = preload("res://Towers/SwordTower/sword_bullet.tscn")
var bulletDamage = 8
var currTargets = []
var curr
const BUILD_COST = 25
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

var upgrade_path_levels = {
	"penetration": 0,
	"damage": 0,
	"ricochet": 0
}

var chosen_upgrade_paths = []
var max_level_path = ""
var ricochet_targets = 0

const UPGRADES = {
	"ricochet": ["Ricochet", preload("res://Sprites/OficialIcons/ricochete.png")],
	"damage": ["Damage", preload("res://Sprites/OficialIcons/força (1).png")],
	"penetration": ["Penetration", preload("res://Sprites/OficialIcons/capacete.png")]
}

@export var penetration_costs: Array[int] = [20, 35, 50]
@export var damage_costs: Array[int] = [25, 40, 60]
@export var ricochet_costs: Array[int] = [30, 50, 75]

@onready var timer = get_node("Upgrade/ReloadBar/Timer")
@onready var head = $Head
var startShooting = false

func get_description(path_id: String):
	var prox = get_path_level(path_id) + 1

	if prox > 3:
		return "Max level reached."

	match path_id:
		"ricochet":
			return "Level %d: the sword bounces to +%d extra enemies." % [prox, prox]
		"damage":
			return "Level %d: bonus damage goes from +%d to +%d." % [prox, (prox - 1) * 2, prox * 2]
		"penetration":
			return "Level %d: ignores %d%% of armor (current: %d%%)." % [prox, prox * 10, (prox - 1) * 10]

	return ""
	
func get_path_level(path_id: String):
	return upgrade_path_levels[path_id]

func buy_upgrade(path_id: String):
	if not can_buy_path_upgrade(path_id):
		return false

	var cost = get_path_cost(path_id)

	Game.base_coins -= cost
	towerVallue += cost

	if not path_id in chosen_upgrade_paths:
		chosen_upgrade_paths.append(path_id)

	upgrade_path_levels[path_id] += 1

	if upgrade_path_levels[path_id] == 3:
		max_level_path = path_id

	recalc()
	upgrades_changed.emit(self)
	return true
	
func get_path_cost(path_id: String):
	var level = get_path_level(path_id)
	var costs: Array[int]

	match path_id:
		"penetration":
			costs = penetration_costs
		"damage":
			costs = damage_costs
		"ricochet":
			costs = ricochet_costs
		_	:
			return -1

	if level >= costs.size():
		return -1

	return Game.discount(costs[level], UP_DISCOUNT)

func can_buy_path_upgrade(path_id: String):
	if not upgrade_path_levels.has(path_id):
		return false

	var level = get_path_level(path_id)

	if level >= 3:
		return false

	if not path_id in chosen_upgrade_paths:
		if chosen_upgrade_paths.size() >= 2:
			return false

	if max_level_path != "" and path_id != max_level_path:
		if level >= 2:
			return false

	var cost = get_path_cost(path_id)

	if cost < 0 or Game.base_coins < cost:
		return false

	return true
	
func recalc():
	range = 400 + Game.get_upgrade_bonus(RANGE_UP) * RANGE_SCALE + 30 * level_range
	bulletDamage = 5 + roundi(Game.get_upgrade_bonus(DAMAGE_UP) * DAMAGE_SCALE) + level_power
	bulletDamage += upgrade_path_levels["damage"] * 2
	armor_pierce = upgrade_path_levels["penetration"] * 0.10
	ricochet_targets = upgrade_path_levels["ricochet"] 
	timer.wait_time = maxf(0.2, 2.0 - Game.get_upgrade_bonus(SPEED_UP) * SPEED_SCALE - 0.1 * level_speed)
	
func _ready():
	timer.one_shot = true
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
	tempBullet.armor_pierce = armor_pierce
	tempBullet.ricochet = ricochet_targets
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
	pass
	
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
