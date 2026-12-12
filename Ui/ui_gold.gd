extends Label

func _process(delta: float):
	self.text = "Gold: " + str(Game.base_coins) 
