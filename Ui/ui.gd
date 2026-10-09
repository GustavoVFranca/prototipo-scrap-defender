extends CanvasLayer

func showUpgradeUi() -> void:
	get_node("UpgradePanel").show()

func _ready() -> void:
	get_node("UpgradePanel").hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
