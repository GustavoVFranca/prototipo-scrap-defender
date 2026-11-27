extends Label


func _process(delta: float):
	self.text = "Wave: " + str(Game.current_wave)  
