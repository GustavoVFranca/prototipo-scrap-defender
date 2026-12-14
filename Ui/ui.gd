extends CanvasLayer

const LEVEL_OFF = preload("res://Sprites/TorresOficiais/upgrade_off.png.png")
const LEVEL_ON = preload("res://Sprites/TorresOficiais/upgrade_on.png.png")

@onready var painel = $UpgradePanel

var torre_selecionada
var torre_antes_do_clique


func _ready() -> void:
	painel.hide()


func reload_panel() -> void:
	var caminhos = torre_selecionada.UPGRADES.keys()

	for i in 3:
		var caminho = caminhos[i]
		var dados = torre_selecionada.UPGRADES[caminho]
		var custo = torre_selecionada.get_path_cost(caminho)
		var nivel = torre_selecionada.get_path_level(caminho)
		var n = str(i + 1)
		var botao = painel.get_node(n + "Buy")

		painel.get_node(n + "Info/Description").text = torre_selecionada.get_description(caminho)
		painel.get_node(n + "Info/Title").text = "MAX" if custo < 0 else "%d coins" % custo
		botao.get_node("Sprite2D").texture = dados[1]
		botao.disabled = not torre_selecionada.can_buy_path_upgrade(caminho)

		for j in 3:
			painel.get_node(n + "Levels/Level" + str(j + 1)).texture = LEVEL_ON if j < nivel else LEVEL_OFF

func comprar_upgrade(indice: int) -> void:
	torre_selecionada.buy_upgrade(torre_selecionada.UPGRADES.keys()[indice])
	reload_panel()


func _on_ricochet_buy_pressed() -> void:
	comprar_upgrade(0)


func _on_damage_buy_pressed() -> void:
	comprar_upgrade(1)


func _on_penetration_buy_pressed() -> void:
	comprar_upgrade(2)


func selecionar_torre(torre) -> void:
	if torre == torre_antes_do_clique:
		return

	torre_selecionada = torre
	torre.mostrar_alcance(true)
	reload_panel()
	painel.show()


func desselecionar_torre() -> void:
	if is_instance_valid(torre_selecionada):
		torre_selecionada.mostrar_alcance(false)

	torre_selecionada = null
	painel.hide()


func _on_button_pressed() -> void:
	desselecionar_torre()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		torre_antes_do_clique = torre_selecionada
		desselecionar_torre()


func _on_sell_pressed() -> void:
	torre_selecionada.sell_tower()
	desselecionar_torre()


func _on_start_pressed() -> void:
	get_node("../PathSpawner").start_stage()


func _on_speed_up_pressed() -> void:
	Engine.time_scale = fmod(Engine.time_scale, 3.0) + 1.0
