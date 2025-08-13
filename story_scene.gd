extends Node2D

@onready var gabriela = $CharacterBody2D/Gabriela
@onready var neighbor_house = $NeighborHouse/NeighborHouse
@onready var question_mark = $NeighborHouse/QuestionMark
@onready var flash_rect = $CircleTransition/FlashRect
@export var transition_time := 1.0  # total duration of the fade-in

@export var move_speed := 200.0
@export var interact_distance := 150.0
@export var pause_before_mark := 0.5
@export var pause_before_flash := 0.5
@export var rainbow_steps := 30  # smoother rainbow

var velocity := Vector2.ZERO
var subject_loaded := false

func _ready():
	question_mark.hide()
	flash_rect.hide()
	flash_rect.modulate.a = 0.0

func _process(delta):
	handle_movement(delta)
	check_house_position()

func handle_movement(delta):
	if subject_loaded:
		velocity.x = 0
	else:
		velocity.x = 0
		if Input.is_action_pressed("ui_left"):
			velocity.x = -move_speed
		elif Input.is_action_pressed("ui_right"):
			velocity.x = move_speed

		gabriela.position.x += velocity.x * delta

func check_house_position():
	if subject_loaded:
		return  # Already triggered

	var house_center_x = neighbor_house.position.x
	if abs(house_center_x - gabriela.position.x) <= interact_distance:
		subject_loaded = true
		velocity.x = 0  # stop Gabriela
		# Pause before showing question mark
		var pause_timer = Timer.new()
		pause_timer.one_shot = true
		pause_timer.wait_time = pause_before_mark
		pause_timer.timeout.connect(_show_question_mark)
		add_child(pause_timer)
		pause_timer.start()

func _show_question_mark():
	question_mark.show()
	# optional bounce
	var tween = create_tween()
	tween.tween_property(question_mark, "position:y", question_mark.position.y - 15, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(question_mark, "position:y", question_mark.position.y, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Pause before flash
	var pause_timer = Timer.new()
	pause_timer.one_shot = true
	pause_timer.wait_time = pause_before_flash
	pause_timer.timeout.connect(_start_flash)
	add_child(pause_timer)
	pause_timer.start()

func _start_flash():
	flash_rect.show()
	flash_rect.modulate = Color(1,1,1,0)
	flash_rect.size = get_viewport_rect().size
	flash_rect.position = Vector2.ZERO

	var tween = create_tween()
	var steps := 20  # smoothness of rainbow fade
	var step_time := transition_time / steps  # duration per step

	# Fade in rainbow gradually
	for i in range(steps):
		var alpha := float(i+1)/steps
		var color := Color.from_hsv(float(i)/steps, 1, 1, alpha)
		tween.tween_property(flash_rect, "modulate", color, step_time)

	# Optional: hold fully opaque briefly
	tween.tween_interval(0.2)

	# Transition to next scene
	tween.tween_callback(_load_question_scene)


func _load_question_scene():
	if Globals.chosen_subject != "":
		QuestionManager.load_questions(Globals.chosen_subject)
		get_tree().change_scene_to_file("res://question_panel.tscn")
