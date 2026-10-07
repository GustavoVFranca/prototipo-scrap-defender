extends StaticBody2D

var Bullet = preload("res://Towers/RedBulet.tscn")
var bulletDamage = 5
var pathName
var currTargets = []
var curr

var reload = 0
var range = 400

@onready var timer = get_node("Upgrade/ProgressBar/Timer")
var startShooting = false

func _process(delta):
	get_node("Upgrade/ProgressBar").global_position = self.position + Vector2(-64, -81)
	if is_instance_valid(curr):
		self.look_at(curr.global_position)
		if timer.is_stopped():
			timer.start()
	else:
		for i in get_node("BulletContainer").get_child_count():
			get_node("BulletContainer").get_child(i).queue_free()

func Shoot():
	var tempBullet = Bullet.instantiate()
	tempBullet.pathName = pathName
	tempBullet.bulletDamage = bulletDamage
	get_node("BulletContainer").add_child(tempBullet)
	tempBullet.global_position = $Aim.global_position
		
func _on_tower_body_entered(body):
	if "EnemyA" in body.name:
		var tempArray = []
		currTargets = get_node("Tower").get_overlapping_bodies()
		
		for i in currTargets:
			if "Enemy" in i.name:
				tempArray.append(i)
		var currTarget = null
		
		for i in tempArray:
			if currTarget == null:
				currTarget = i.get_node("../")
			else: 
				if i.get_parent().get_progress() > currTarget.get_progress():
					currTarget = i.get_node("../")
				
		curr = currTarget		
		pathName = currTarget.get_parent().name
		
func _on_tower_body_exited(body):
	currTargets = get_node("Tower").get_overlapping_bodies()


func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int):
	if event is InputEventMouseButton and event.button_mask == 1:
		var towerPath = get_tree().get_root().get_node("Main/Towers")
		for i in towerPath.get_child_count():
			if towerPath.get_child(i).name != self.name:
				towerPath.get_child(i).get_node("Upgrade/UpgradePanel").hide()
		get_node("Upgrade/UpgradePanel").visible = !get_node("Upgrade/UpgradePanel").visible
		get_node("Upgrade/UpgradePanel").global_position = self.position + Vector2(-571,81)


func _on_timer_timeout():
	Shoot()
