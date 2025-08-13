extends Node

var questions: Array = []
var answered_indices: Array = []
var current_question: Dictionary = {}

func _ready() -> void:
	randomize()

func load_questions(selected_subject: String = "") -> void:
	var file_path = "res://data/" + selected_subject + "_question.json"
	if not FileAccess.file_exists(file_path):
		push_error("Questions file not found for subject " + selected_subject)
		return
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		push_error("Could not open " + file_path)
		return
	
	var data = file.get_as_text()
	file.close()
	
	var result = JSON.parse_string(data)
	if result == null:
		push_error("Failed to parse JSON")
		return
	
	questions = result
	answered_indices.clear()
	current_question = {}
	print("Questions loaded:", questions)

func pick_new_question():
	if answered_indices.size() >= questions.size():
		current_question = {}
		return null  # all questions answered
	
	var available_indices = []
	for i in range(questions.size()):
		if i not in answered_indices:
			available_indices.append(i)
	
	if available_indices.is_empty():
		current_question = {}
		return null
	
	var random_index = available_indices[randi() % available_indices.size()]
	answered_indices.append(random_index)
	current_question = questions[random_index]
	return current_question


func get_current_question():
	return current_question

func is_correct_answer(selected_option: int) -> bool:
	if current_question.is_empty():
		return false
	return selected_option == current_question["correct_option"]

func reset() -> void:
	answered_indices.clear()
	current_question = {}
