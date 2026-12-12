extends Label

func _process(delta: float):
	self.text = "Health: " + str(Game.base_health) 
