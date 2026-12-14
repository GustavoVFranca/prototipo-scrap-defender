extends Panel

@onready var tower = preload("res://Towers/CanonTower/cannon_tower.tscn")
@onready var tower_price = $TowerPrice
const CannonTower = preload("res://Towers/CanonTower/cannon_tower.gd")
const COST = CannonTower.BUILD_COST
const DISCOUNT = preload("res://Upgrades/tower_discount.tres")
const UI_LIMIT_X = 1620

var build_image: Image
var ghost: Node2D = null

func _ready():
	atualizar_preco()
	
func _cost() -> int:
	return Game.discount(COST, DISCOUNT)


func _get_build_image() -> Image:
	if build_image == null:
		var level = get_tree().get_first_node_in_group("level")
		if level and level.build_mask:
			build_image = level.build_mask.get_image()
	return build_image


func _can_build_here(pos: Vector2) -> bool:
	var img = _get_build_image()
	if img == null:
		return false
	var p = Vector2i(pos)
	if p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height():
		return false
	return img.get_pixelv(p).r > 0.5


func _on_gui_input(event: InputEvent):
	if Game.base_coins < _cost():
		return

	if event is InputEventMouseButton and event.button_mask == 1:
		if ghost != null:
			return
		ghost = tower.instantiate()
		add_child(ghost)
		ghost.process_mode = Node.PROCESS_MODE_DISABLED
		ghost.global_position = event.global_position

	elif event is InputEventMouseMotion and event.button_mask == 1:
		if ghost != null:
			ghost.global_position = event.global_position

			var targets = ghost.get_node("TowerDetector").get_overlapping_bodies()
			var tile_ok = _can_build_here(event.global_position)
			var pode = tile_ok and targets.size() == 0 and event.global_position.x < UI_LIMIT_X

			if pode:
				ghost.get_node("Area").modulate = Color(0, 1, 0, 0.3)
			else:
				ghost.get_node("Area").modulate = Color(1, 0, 0, 0.3)

	elif event is InputEventMouseButton and event.button_mask == 0:
		if ghost != null:
			var targets = ghost.get_node("TowerDetector").get_overlapping_bodies()
			var tile_ok = _can_build_here(event.global_position)
			var pode = tile_ok and targets.size() == 0 and event.global_position.x < UI_LIMIT_X

			if pode:
				var cost = _cost()
				var nova = tower.instantiate()
				get_tree().get_root().get_node("MainOf/Towers").add_child(nova)

				var ui = get_node("/root/MainOf/UI")
				nova.selecionada.connect(ui.selecionar_torre)

				nova.global_position = event.global_position
				nova.get_node("Area").hide()
				nova.towerVallue = cost
				Game.base_coins -= cost

			ghost.queue_free()
			ghost = null
			
func atualizar_preco():
		tower_price.text = str(_cost())
