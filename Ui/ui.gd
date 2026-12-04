extends CanvasLayer

var torre_selecionada
var torre_antes_do_clique = null

func atualizar_painel():
	var botoes = $UpgradePanel/HBoxContainer
	botoes.get_node("Range/Label").text = str(torre_selecionada.range)
	botoes.get_node("Power/Label").text = str(torre_selecionada.bulletDamage)
	botoes.get_node("AttackSpeed/Label").text = "%.1f s" % torre_selecionada.timer.wait_time
	
func showUpgradeUi() -> void:
	get_node("UpgradePanel").show()

func _ready() -> void:
	get_node("UpgradePanel").hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func selecionar_torre(torre):
	if torre == torre_antes_do_clique:
		return
	if is_instance_valid(torre_selecionada):
		torre_selecionada.mostrar_alcance(false)
	
	torre_selecionada = torre
	atualizar_painel()
	torre_selecionada.mostrar_alcance(true)
	showUpgradeUi()
	
func desselecionar_torre() -> void:
	if is_instance_valid(torre_selecionada):
		torre_selecionada.mostrar_alcance(false)

	torre_selecionada = null
	$UpgradePanel.hide()
	
func _on_range_pressed():
	if is_instance_valid(torre_selecionada):
		torre_selecionada.upgrade_range()
		$UpgradePanel/HBoxContainer/Range/Label.text = str(torre_selecionada.range)
		
func _on_power_pressed():
	if is_instance_valid(torre_selecionada):
		torre_selecionada.upgrade_power()
		atualizar_painel()

func _on_attack_speed_pressed():
	if is_instance_valid(torre_selecionada):
		torre_selecionada.upgrade_attack_speed()
		atualizar_painel()
		
func _on_button_pressed() -> void:
	desselecionar_torre()
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			torre_antes_do_clique = torre_selecionada
			desselecionar_torre()

func _on_sell_pressed() -> void:
	torre_selecionada.sell_tower()
	desselecionar_torre()


func _on_start_pressed() -> void:
	get_node("../PathSpawner").start_stage()


func _on_speed_up_pressed() -> void:
	if Engine.time_scale == 1.0:
		Engine.time_scale = 2.0
		$StartPanel/SpeedUp.text = "2x"
	elif Engine.time_scale == 2:
		Engine.time_scale = 3.0
		$StartPanel/SpeedUp.text = "3x"
	else:
		Engine.time_scale = 1.0	
		$StartPanel/SpeedUp.text = "1x"
