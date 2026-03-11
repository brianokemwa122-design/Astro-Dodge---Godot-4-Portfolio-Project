extends Node2D

const METEOR_MIN_SPEED := 220.0
const METEOR_MAX_SPEED := 420.0
const STAR_MIN_SPEED := 180.0
const STAR_MAX_SPEED := 260.0

@onready var player = $Player
@onready var score_label = $Hud/ScoreLabel
@onready var best_label = $Hud/BestLabel
@onready var message_label = $Hud/MessageLabel
@onready var spawn_timer = $SpawnTimer
@onready var star_timer = $StarTimer
@onready var difficulty_timer = $DifficultyTimer
@onready var stars_layer = $Stars

var score := 0
var best_score := 0
var game_over := false
var meteor_speed_bonus := 0.0

func _ready() -> void:
	randomize()
	spawn_timer.timeout.connect(_spawn_meteor)
	star_timer.timeout.connect(_spawn_star)
	difficulty_timer.timeout.connect(_increase_difficulty)
	update_hud()
	_draw_background_stars()

func _process(_delta: float) -> void:
	if game_over and Input.is_action_just_pressed("restart"):
		restart_game()

func _physics_process(delta: float) -> void:
	for child in get_children():
		if child.has_meta("velocity"):
			child.position += child.get_meta("velocity") * delta
			if child.position.y > 820:
				if child.get_meta("kind") == "meteor" and not game_over:
					_add_score(1)
				child.queue_free()
	_check_collisions()

func _spawn_meteor() -> void:
	if game_over:
		return
	var meteor := Area2D.new()
	meteor.position = Vector2(randf_range(50.0, 1230.0), -40.0)
	meteor.set_meta("kind", "meteor")
	meteor.set_meta("velocity", Vector2(randf_range(-30.0, 30.0), randf_range(METEOR_MIN_SPEED + meteor_speed_bonus, METEOR_MAX_SPEED + meteor_speed_bonus)))
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 22.0
	collision.shape = shape
	meteor.add_child(collision)
	meteor.add_to_group("hazards")
	meteor.script = null
	add_child(meteor)
	meteor.queue_redraw()
	meteor.draw.connect(_draw_meteor.bind(meteor))

func _spawn_star() -> void:
	if game_over:
		return
	var star := Area2D.new()
	star.position = Vector2(randf_range(60.0, 1220.0), -30.0)
	star.set_meta("kind", "star")
	star.set_meta("velocity", Vector2(0, randf_range(STAR_MIN_SPEED, STAR_MAX_SPEED)))
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 16.0
	collision.shape = shape
	star.add_child(collision)
	star.add_to_group("stars")
	add_child(star)
	star.queue_redraw()
	star.draw.connect(_draw_star.bind(star))

func _draw_meteor(target: CanvasItem) -> void:
	target.draw_circle(Vector2.ZERO, 22.0, Color("7b2cbf"))
	target.draw_circle(Vector2(-8, -4), 5.0, Color("240046"))
	target.draw_circle(Vector2(8, 6), 4.0, Color("240046"))
	target.draw_circle(Vector2(3, -10), 3.5, Color("240046"))

func _draw_star(target: CanvasItem) -> void:
	var pts := PackedVector2Array([
		Vector2(0, -16), Vector2(5, -5), Vector2(16, -5), Vector2(8, 2),
		Vector2(11, 14), Vector2(0, 7), Vector2(-11, 14), Vector2(-8, 2),
		Vector2(-16, -5), Vector2(-5, -5)
	])
	target.draw_polygon(pts, [Color("ffd166")])
	target.draw_circle(Vector2.ZERO, 3.0, Color("fff3b0"))

func _check_collisions() -> void:
	if game_over:
		return
	for hazard in get_tree().get_nodes_in_group("hazards"):
		if player.overlaps_area(hazard):
			trigger_game_over()
			return
	for star in get_tree().get_nodes_in_group("stars"):
		if player.overlaps_area(star):
			_add_score(5)
			star.queue_free()

func _increase_difficulty() -> void:
	meteor_speed_bonus += 35.0
	spawn_timer.wait_time = max(0.35, spawn_timer.wait_time - 0.07)

func _add_score(points: int) -> void:
	score += points
	if score > best_score:
		best_score = score
	update_hud()

func update_hud() -> void:
	score_label.text = "Score: %d" % score
	best_label.text = "Best: %d" % best_score

func trigger_game_over() -> void:
	game_over = true
	player.die()
	spawn_timer.stop()
	star_timer.stop()
	difficulty_timer.stop()
	message_label.text = "Game Over\nScore: %d\nPress R to restart" % score

func restart_game() -> void:
	for node in get_children():
		if node is Area2D and node != player:
			node.queue_free()
	game_over = false
	score = 0
	meteor_speed_bonus = 0.0
	player.reset_player(Vector2(640, 600))
	message_label.text = "Move with WASD\nCollect stars, avoid meteors\nPress R to restart"
	update_hud()
	spawn_timer.wait_time = 0.9
	spawn_timer.start()
	star_timer.start()
	difficulty_timer.start()

func _draw_background_stars() -> void:
	for i in 90:
		var star := ColorRect.new()
		star.color = Color(1, 1, 1, randf_range(0.15, 0.8))
		star.size = Vector2.ONE * randf_range(2.0, 4.0)
		star.position = Vector2(randf_range(0.0, 1280.0), randf_range(0.0, 720.0))
		stars_layer.add_child(star)
