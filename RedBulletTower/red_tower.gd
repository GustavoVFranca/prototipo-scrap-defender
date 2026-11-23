extends StaticBody2D

signal selecionada(torre)
var Bullet = preload("res://RedBulletTower/red_bullet.tscn")
var bulletDamage = 5
var currTargets = []
var curr

var reload = 0
var range = 400

@onready var timer = get_node("Upgrade/ReloadBar/Timer")
var startShooting = false

func _process(delta):
	curr = find_target()
	get_node("Upgrade/ReloadBar").global_position = self.position + Vector2(-64, -81)
	if is_instance_valid(curr):
		self.look_at(curr.global_position)
		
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
		var towerPath = get_tree().get_root().get_node("MainOf/Towers")
		for i in towerPath.get_child_count():
			if towerPath.get_child(i).name != self.name:
				towerPath.get_child(i).get_node("Upgrade/UpgradePanel").hide()
		get_node("Upgrade/UpgradePanel").visible = !get_node("Upgrade/UpgradePanel").visible
		get_node("Upgrade/UpgradePanel").global_position = self.position + Vector2(-571,81)


func _on_timer_timeout():
	Shoot()



func upgrade_range():
	range += 30

func _on_range_pressed():
	upgrade_range()

func upgrade_power():
	bulletDamage += 1

func _on_power_pressed():
	upgrade_power()
	
func upgrade_attack_speed():
	if reload <= 2:
		reload += 0.1
	timer.wait_time = 3 - reload

func _on_attack_speed_pressed():
	upgrade_attack_speed()

func mostrar_alcance(mostrar: bool) -> void:
	$Tower/CollisionShape2D.visible = mostrar
	
func Update_powers():
	get_node("Upgrade/UpgradePanel/HBoxContainer/AttackSpeed/Label").text = str(3 - reload)
	get_node("Upgrade/UpgradePanel/HBoxContainer/Power/Label").text = str(bulletDamage)
	get_node("Upgrade/UpgradePanel/HBoxContainer/Range/Label").text = str(range)
	
	get_node("Tower/CollisionShape2D").shape.radius = range
	

func _on_range_mouse_entered():
	get_node("Tower/CollisionShape2D").show()

func _on_range_mouse_exited():
	get_node("Tower/CollisionShape2D").hide()
