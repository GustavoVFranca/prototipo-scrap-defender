extends CollisionShape2D

func _ready() -> void:
	hide()


func _draw():
	var cen = Vector2(0,0)
	var red = get_parent().get_parent().range
	var col = Color(255,255,255, 0.3)
	draw_circle(cen, red, col)
	
