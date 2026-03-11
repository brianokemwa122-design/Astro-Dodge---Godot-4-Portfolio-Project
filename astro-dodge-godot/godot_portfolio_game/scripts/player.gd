extends Area2D

@export var speed: float = 420.0
var viewport_size := Vector2(1280, 720)
var alive := true

func _ready() -> void:
	viewport_size = get_viewport_rect().size
	queue_redraw()

func _process(delta: float) -> void:
	if not alive:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	position += direction * speed * delta
	position.x = clamp(position.x, 28.0, viewport_size.x - 28.0)
	position.y = clamp(position.y, 28.0, viewport_size.y - 28.0)

func die() -> void:
	alive = false
	queue_redraw()

func reset_player(start_pos: Vector2) -> void:
	position = start_pos
	alive = true
	queue_redraw()

func _draw() -> void:
	var hull_color := Color("4cc9f0") if alive else Color("6c757d")
	var core_color := Color("f72585") if alive else Color("343a40")
	draw_circle(Vector2.ZERO, 24.0, hull_color)
	draw_circle(Vector2.ZERO, 10.0, core_color)
	draw_polygon(PackedVector2Array([
		Vector2(0, -34), Vector2(10, -10), Vector2(22, 16),
		Vector2(0, 10), Vector2(-22, 16), Vector2(-10, -10)
	]), [Color("f1fa8c")])
