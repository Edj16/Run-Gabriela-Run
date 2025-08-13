extends Node2D

@onready var gabriela_body = $CharacterBody2D           # CharacterBody2D node
@onready var gabriela_sprite = $CharacterBody2D/Gabriela  # AnimatedSprite2D

@onready var neighbor_house = $NeighborHouse/NeighborHouse
@onready var question_mark = $NeighborHouse/QuestionMark
@onready var flash_rect = $CircleTransition/FlashRect
@onready var time_life = $TimeLife
@onready var next_icon = $NextSceneIcon

@export var move_speed := 200.0
@export var interact_distance := 600.0
@export var pause_before_mark := 0.5
@export var pause_before_flash := 0.5
@export var transition_time := 1.0
@export var rainbow_steps := 30

var velocity := Vector2.ZERO
var subject_loaded := false
var in_question := false

func _ready():
	next_icon.hide()
	question_mark.hide()
	flash_rect.hide()
	flash_rect.modulate.a = 0.0
	_update_time_life_icons()

func _process(delta):
	if not in_question:
		handle_movement(delta)
	check_house_position()

func handle_movement(delta):
	var input_dir = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	
	# Move CharacterBody2D
	gabriela_body.velocity.x = input_dir * move_speed
	
	# Flip sprite depending on direction
	if input_dir != 0:
		gabriela_sprite.flip_h = input_dir < 0

	# Move using physics
	gabriela_body.move_and_slide()

	# Clamp horizontal position
	var min_x = 0
	var max_x = 1170
	gabriela_body.position.x = clamp(gabriela_body.position.x, min_x, max_x)

func check_house_position():
	var distance = gabriela_body.position.x

	if distance >= interact_distance and not subject_loaded:
		subject_loaded = true
		in_question = true
		var pause_timer = Timer.new()
		pause_timer.one_shot = true
		pause_timer.wait_time = pause_before_mark
		pause_timer.timeout.connect(_show_question_mark)
		add_child(pause_timer)
		pause_timer.start()
	#elif distance < interact_distance and subject_loaded:
		#subject_loaded = false

	# If Gabriela exits scene to the right
	if gabriela_body.position.x > 1160:
		if not in_question:
			subject_loaded = false
			in_question = true
			get_tree().change_scene_to_file("res://story_scene.tscn")

func _show_question_mark():
	question_mark.show()
	var tween = create_tween()
	tween.tween_property(question_mark, "position:y", question_mark.position.y - 15, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(question_mark, "position:y", question_mark.position.y, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Delay before starting flash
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
	for i in range(rainbow_steps):
		var alpha = float(i+1)/rainbow_steps
		var color = Color.from_hsv(float(i)/rainbow_steps, 1, 1, alpha)
		tween.tween_property(flash_rect, "modulate", color, transition_time / rainbow_steps)

	tween.tween_interval(0.2)
	tween.tween_callback(_show_question_panel_delayed)

func _show_question_panel_delayed():
	# Add a short delay so player can see flash
	var timer = Timer.new()
	timer.one_shot = true
	timer.wait_time = 0.5  # half-second pause
	timer.timeout.connect(_show_question_panel)
	add_child(timer)
	timer.start()

func _show_question_panel():
	if Globals.chosen_subject != "":
		QuestionManager.load_questions(Globals.chosen_subject)
		var question_panel_scene = preload("res://question_panel.tscn").instantiate()
		add_child(question_panel_scene)
		question_panel_scene.connect("question_answered", Callable(self, "_on_question_answered"))

func _on_question_answered():
	in_question = false
	next_icon.show()
	question_mark.hide()
	flash_rect.hide()
	_update_time_life_icons()

	# Check if 5 questions answered
	#if Globals.life == 0:
		#get_tree().change_scene_to_file("res://main.tscn")
	#if Globals.questions_answered >= Globals.max_questions:
		#if Globals.questions_correct == Globals.max_questions:
			#get_tree().change_scene_to_file("res://congrats_scene.tscn")
		##get_tree().change_scene_to_file("res://main.tscn")

func _update_time_life_icons():
	for i in range(1, 4):
		var icon = time_life.get_node("life" + str(i))
		icon.visible = i <= Globals.life
