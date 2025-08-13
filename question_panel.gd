extends Node2D

@onready var game_manager = QuestionManager

@onready var question_label = $CanvasLayer/QuestionLabel
@onready var option_button_1 = $CanvasLayer/Control/Choice1
@onready var option_button_2 = $CanvasLayer/Control/Choice2
@onready var option_button_3 = $CanvasLayer/Control/Choice3
@onready var feedback_label = $CanvasLayer/FeedbackLabel
@onready var option_button_1_label = $CanvasLayer/Control/Choice1/Label
@onready var option_button_2_label = $CanvasLayer/Control/Choice2/Label
@onready var option_button_3_label = $CanvasLayer/Control/Choice3/Label
@onready var time_life = $TimeLife
@onready var life1 = $TimeLife/life1
@onready var life2 = $TimeLife/life2
@onready var life3 = $TimeLife/life3

@onready var answer_panel = $CanvasLayer/AnswerPanel
@onready var answer_label = $CanvasLayer/AnswerPanel/AnswerLabel

var life := 3

func _ready():
	option_button_1.pressed.connect(_on_option_button_pressed.bind(1))
	option_button_2.pressed.connect(_on_option_button_pressed.bind(2))
	option_button_3.pressed.connect(_on_option_button_pressed.bind(3))

	feedback_label.text = ""
	load_question()

func load_question():
	var q = game_manager.pick_new_question() # ✅ always pick new one
	if q == null:
		question_label.text = "No more questions!"
		option_button_1.disabled = true
		option_button_2.disabled = true
		option_button_3.disabled = true
		answer_panel.hide()
		return

	question_label.text = q["question"]
	option_button_1_label.text = q["option1"]
	option_button_2_label.text = q["option2"]
	option_button_3_label.text = q["option3"]

	feedback_label.text = ""
	time_life.show()
	answer_panel.hide()
	option_button_1.disabled = false
	option_button_2.disabled = false
	option_button_3.disabled = false

func _on_option_button_pressed(selected_option: int):
	_check_answer(selected_option)

func _check_answer(selected_option: int) -> void:
	var q = game_manager.get_current_question()
	if q.is_empty():
		return

	# Show correct answer
	var key = "option" + str(int(q["correct_option"]))
	answer_label.text = q[key]
	answer_panel.show()
	time_life.hide()

	if game_manager.is_correct_answer(selected_option):
		feedback_label.text = "Correct!"
	else:
		feedback_label.text = "Wrong!"
		var life_death = $TimeLife.get_node("life" + str(life))
		life_death.texture = load("res://assets/timeDeath.tres")
		life -= 1

		if life <= 0:
			feedback_label.text = "Game Over!"
			await get_tree().create_timer(2.0).timeout
			get_tree().change_scene_to_file("res://main.tscn")
			return # stop here so we don't load a new question

	await get_tree().create_timer(2.0).timeout
	load_question()
