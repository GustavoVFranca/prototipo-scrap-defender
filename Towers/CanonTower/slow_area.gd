
extends Area2D

var slow_multiplier = 0.85
var duration = 2.0
var radius = 70.0

var enemies_inside = []

func _ready():
	modulate = Color.WHITE

	var shape = CircleShape2D.new()
	shape.radius = radius
	$CollisionShape2D.shape = shape

	criar_visual()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	await get_tree().create_timer(duration).timeout

	for enemy in enemies_inside:
		if is_instance_valid(enemy):
			enemy.slow = 1.0

	queue_free()


func criar_visual():
	var visual = $Polygon2D
	var pontos = PackedVector2Array()

	for i in range(48):
		var angulo = TAU * i / 48
		pontos.append(Vector2(cos(angulo), sin(angulo)) * radius)

	visual.polygon = pontos
	visual.color = Color(0.47, 0.31, 0.17, 0.1
	)
	visual.z_index = 10
	visual.position = Vector2.ZERO


func _on_body_entered(body):
	if body.is_in_group("enemies"):
		body.slow = slow_multiplier
		enemies_inside.append(body)


func _on_body_exited(body):
	if body in enemies_inside:
		body.slow = 1.0
		enemies_inside.erase(body)
