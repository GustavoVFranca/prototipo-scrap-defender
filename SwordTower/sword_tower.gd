extends StaticBody2D

signal selecionada(torre)
var Bullet = preload("res://SwordTower/sword_bullet.tscn")
var bulletDamage = 5
var currTargets = []
var curr
const BUILD_COST = 8
var towerVallue = BUILD_COST

var reload = 0
var range = 400

@onready var timer = get_node("Upgrade/ReloadBar/Timer")
@onready var head = $Head
var startShooting = false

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
		
func Shoot():
	if not is_instance_valid(curr):
		return
	var tempBullet = Bullet.instantiate()
	tempBullet.target_node = curr
	tempBullet.bulletDamage = bulletDamage
	get_node("BulletContainer").add_child(tempBullet)
	tempBullet.global_position = $Aim.global_position
		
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
	if Game.base_coins >= 2:
		range += 30
		Game.base_coins -= 2
		towerVallue += 2

func upgrade_power():
	if Game.base_coins >= 3:
		bulletDamage += 1
		Game.base_coins -= 3
		towerVallue += 3

func upgrade_attack_speed():
	if Game.base_coins >= 3 and reload < 1.0:
		reload = minf(reload + 0.1, 1.0)
		timer.wait_time = 2.0 - reload
		Game.base_coins -= 3
		towerVallue += 3
		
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
