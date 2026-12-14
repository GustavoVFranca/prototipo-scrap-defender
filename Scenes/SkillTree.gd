extends Control
var button
const MAIN_MENU = "res://Scenes/main_menu.tscn"

func _ready():
	hide_buttons()
	lines()

func _process(delta: float) -> void:
	show_unlocked_upgrades()
	
	

func set_current_button(current_button:Button):
	button = current_button
	show_button_info()
	 
func show_button_info() -> void:
	var upgrade: UpgradeData = button.upgrade
	var level = Game.upgrade_levels.get(upgrade.id, 0)
		
	var panel = $UpgradeInfo
	panel.position.x = button.position.x + (button.size.x - panel.size.x) / 2
	panel.position.y = button.position.y - panel.size.y - 12
	
	var title = "%s (%d  /  %d)" % [upgrade.title,level, upgrade.levels.size()]
	var details = upgrade.description
	if level < upgrade.levels.size():
		var next_level = upgrade.levels[level]
		var bonus_line = upgrade.bonus_text.replace("{bonus}", String.num(next_level.bonus))
		details += "\n%s | Cost: %d" % [bonus_line, next_level.cost]
	else:
		details += "\nMax level"
	
	

	panel.show_upgrade_info(title, details)

func hide_upgrade_panel() -> void:
	$UpgradeInfo.hide_upgrade_info()

func show_unlocked_upgrades():
	for button in get_tree().get_nodes_in_group("upgrade_buttons"):
		var prerequisite = button.upgrade.prerequisite 
		if prerequisite == null:
			button.show()
			continue
		elif Game.upgrade_levels.get(prerequisite.id, 0) >= 1:
			button.show()
			
		var line = button.get_node("UpgradeLine")
		var level = Game.upgrade_levels.get(button.upgrade.id, 0)
		if level >= 1:
			line.default_color = Color.WHITE
			
func hide_buttons():
	for button in get_tree().get_nodes_in_group("upgrade_buttons"):
		button.hide()

func lines():
	var buttons = get_tree().get_nodes_in_group("upgrade_buttons")
	
	for button in buttons:
		var prerequisite = button.upgrade.prerequisite
		if prerequisite == null:
			continue

		for other_button in buttons:
			if other_button.upgrade == prerequisite:
				var line = $LineModel.duplicate()
				line.name = "UpgradeLine"
				button.add_child(line)
				line.show()
			
				var start = other_button.get_global_rect().get_center()
				start.y = other_button.get_global_rect().end.y

				var end = button.get_global_rect().get_center()
				end.y = button.get_global_rect().position.y

				line.add_point(line.to_local(start))
				line.add_point(line.to_local(end))
				break

func _on_play_pressed() -> void:
	Game.start_run()
	get_tree().change_scene_to_file("res://Scenes/main_of.tscn")


func _on_menu_pressed() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(MAIN_MENU)
