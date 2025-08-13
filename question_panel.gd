extends Node2D

signal question_answered  # emits to story scene

@onready var game_manager = QuestionManager
@onready var question_label = $CanvasLayer/QuestionLabel
@onready var option_button_1 = $CanvasLayer/Control/Choice1
@onready var option_button_2 = $CanvasLayer/Control/Choice2
@onready var option_button_3 = $CanvasLayer/Control/Choice3
@onready var feedback_label = $CanvasLayer/FeedbackLabel
@onready var option_button_1_label = $CanvasLayer/Control/Choice1/Label
@onready var option_button_2_label = $CanvasLayer/Control/Choice2/Label
@onready var option_button_3_label = $CanvasLayer/Control/Choice3/Label
@onready var answer_panel = $CanvasLayer/AnswerPanel
@onready var answer_label = $CanvasLayer/AnswerPanel/AnswerLabel
@onready var end_image = $CanvasLayer/EndImage
@onready var color_overlay = $CanvasLayer/ColorOverlay

func _ready():
	
	option_button_1.pressed.connect(_on_option_button_pressed.bind(1))
	option_button_2.pressed.connect(_on_option_button_pressed.bind(2))
	option_button_3.pressed.connect(_on_option_button_pressed.bind(3))

	feedback_label.text = ""
	load_question()
	
	end_image.hide()
	color_overlay.hide()
	end_image.stretch_mode = TextureRect.STRETCH_SCALE
	end_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE

func load_question():
	var q = game_manager.pick_new_question()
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
	answer_panel.hide()
	option_button_1.disabled = false
	option_button_2.disabled = false
	option_button_3.disabled = false
	

func _on_option_button_pressed(selected_option: int):
	_check_answer(selected_option)
	
func _check_answer(selected_option: int):
	var q = game_manager.get_current_question()
	if q.is_empty():
		return

	# Show correct answer
	var key = "option" + str(int(q["correct_option"]))
	answer_label.text = q[key]
	answer_panel.show()

	# Check answer
	var correct = game_manager.is_correct_answer(selected_option)
	if correct:
		feedback_label.text = "Correct!"
		color_overlay.color = Color(0, 1, 0, 0.4) # greenanswer_label
		color_overlay.show()
		Globals.questions_correct += 1
	else:
		feedback_label.text = "Wrong!"
		color_overlay.color = Color(1, 0, 0, 0.4) # red
		color_overlay.show()
		if Globals.life > 0:
			Globals.life -= 1

	Globals.questions_answered += 1

	# Check if end of question sequence or life depleted
	if Globals.questions_answered >= Globals.max_correct_questions or Globals.life <= 0:
		_show_end_sequence()
	else:
		# Prepare for next question after a short delay
		await get_tree().create_timer(1.5).timeout
		queue_free()
		emit_signal("question_answered")


func _show_end_sequence():
	# Fade in overlay
	color_overlay.hide()
	color_overlay.modulate.a = 0.0
	var overlay_tween = create_tween()
	overlay_tween.tween_property(color_overlay, "modulate:a", 0.6, 0.5)

	# Decide which end image to show
	if Globals.questions_correct >= 5:
		end_image.texture = load("res://background/endSchool.png")
	else:
		end_image.texture = load("res://background/lostEnd.png")

	end_image.show()

	# Optional extra transition for win
	if Globals.questions_correct >= 5:
		await get_tree().create_timer(4.0).timeout
		end_image.texture = load("res://background/wonEnd.png")

	# Wait before moving to main menu
	await get_tree().create_timer(4.0).timeout
	get_tree().change_scene_to_file("res://main.tscn")
