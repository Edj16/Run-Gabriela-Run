extends Node2D

@onready var dialogue_data: Node2D = $Dialogue
@onready var background: TextureRect = $Background
@onready var char_gabriela: AnimatedSprite2D = $Control/Gabriela

# Inside Dialog → TextureRect → Name & RichTextLabel
@onready var dialog_panel: Node = $Control/Dialog
@onready var name_label: Label = dialog_panel.get_node("TextureRect/Name")
@onready var dialog_label: RichTextLabel = dialog_panel.get_node("TextureRect/RichTextLabel")

@onready var prev_btn: TextureButton = $Control/prev
@onready var next_btn: TextureButton = $Control/next

# Choice UI
@onready var choice_panel: Control = $Control/ChoicePanel
@onready var choice_buttons := [
	$Control/ChoicePanel/choice1,
	$Control/ChoicePanel/choice2,
	$Control/ChoicePanel/choice3
]


var current_scene: String = "scene1"
var content: Array = []
var idx: int = 0
var music_player: AudioStreamPlayer

# Typing effect variables
var full_text: String = ""
var displayed_text: String = ""
var typing_speed: float = 0.03
var char_index: int = 0
var typing: bool = false
var typing_timer: Timer

# Delay variables
var dialogue_delay_timer: Timer
var dialogue_delay: float = 0.5

func _ready() -> void:
	prev_btn.pressed.connect(_on_prev_pressed)
	next_btn.pressed.connect(_on_next_pressed)

	# Typing timer
	typing_timer = Timer.new()
	typing_timer.wait_time = typing_speed
	typing_timer.one_shot = false
	typing_timer.timeout.connect(_on_typing_step)
	add_child(typing_timer)

	# Delay timer
	dialogue_delay_timer = Timer.new()
	dialogue_delay_timer.wait_time = dialogue_delay
	dialogue_delay_timer.one_shot = true
	dialogue_delay_timer.timeout.connect(_on_dialogue_delay_timeout)
	add_child(dialogue_delay_timer)

	load_scene(current_scene)

func load_scene(scene_name: String) -> void:
	var scene_data: Dictionary = dialogue_data.story[scene_name]
	content = scene_data.get("content", [])
	idx = 0

	# Set background
	var bg_path = "res://background/" + scene_data["background_image"]
	if ResourceLoader.exists(bg_path):
		background.texture = load(bg_path)
		background.stretch_mode = TextureRect.STRETCH_SCALE
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE

	# Music
	if scene_data["music"] != "":
		if music_player:
			music_player.queue_free()
		music_player = AudioStreamPlayer.new()
		add_child(music_player)
		var music_path = "res://assets/music/" + scene_data["music"]
		if ResourceLoader.exists(music_path):
			music_player.stream = load(music_path)
			music_player.play()

	# Dialogue or Choices
	if content.is_empty():
		if "choices" in scene_data and scene_data["choices"].size() > 0:
			_show_choices(scene_data["choices"])		
		
		elif scene_data.get("type", "") == "movement":
			choice_panel.hide()
			get_tree().change_scene_to_file("res://story_scene.tscn")
			
			# Save chosen subject (if any) so StoryScene can use it later
			#if "subject" in scene_data:
				#Globals.chosen_subject = scene_data["subject"]  # Or use autoload singleton
				
		elif "question" in scene_data:
			#set the subject
			choice_panel.hide()
			get_tree().change_scene_to_file("res://story_scene.tscn")
			
			if "subject" in scene_data:
				QuestionManager.load_questions(scene_data["subject"].to_lower())
				get_tree().change_scene_to_file("res://question_panel.tscn")
			
		else:
			# No content, no choices → auto-skip to next scene
			if "transition_to" in scene_data and scene_data["transition_to"] != "":
				current_scene = scene_data["transition_to"]
				load_scene(current_scene)
	else:
		choice_panel.hide()
		show_line()
		
var chosen_subject := ""  # stores the picked subject

func _show_choices(choices: Array) -> void:
	# Hide dialogue UI
	dialog_panel.hide()
	prev_btn.hide()
	next_btn.hide()

	# Show choice panel
	choice_panel.show()

	for i in range(choice_buttons.size()):
		if i < choices.size():
			var choice_data = choices[i]
			choice_buttons[i].text = choice_data.get("text", "Choice")
			choice_buttons[i].show()

			for conn in choice_buttons[i].pressed.get_connections():
				choice_buttons[i].pressed.disconnect(conn["callable"])

		   	 # Connect button
			choice_buttons[i].pressed.connect(func():
				# Store the chosen subject globally
				Globals.chosen_subject = choice_data.get("text", "").to_lower()
				# Hide choices and move to story scene
				choice_panel.hide()
				get_tree().change_scene_to_file("res://story_scene.tscn"))
		else:
				choice_buttons[i].hide()


func _on_choice_selected(choice: Dictionary) -> void:
	var selected_subject = choice["text"].to_lower()
	#store subject
		# Store subject so QuestionManager can load questions later
	QuestionManager.load_questions(selected_subject)

	# Move to next scene
	current_scene = choice.get("next_scene", "")
	if current_scene != "":
		load_scene(current_scene)
	
func show_line() -> void:
	if idx < content.size():
		var line_parts: Array = content[idx].split("||")
		var speaker: String = line_parts[0]
		full_text = line_parts[1]
		displayed_text = ""
		char_index = 0
		typing = true

		# Hide UI first
		dialog_panel.modulate.a = 0.0
		dialog_panel.hide()
		prev_btn.modulate.a = 0.0
		prev_btn.hide()
		next_btn.modulate.a = 0.0
		next_btn.hide()

		name_label.text = speaker
		dialog_label.text = ""

		# Character action
		if line_parts.size() >= 3:
			_handle_character_action(line_parts[2])

		# Layout (character + text panel positions)
		if line_parts.size() >= 4:
			_handle_layout(line_parts[3])

		# Delay before showing
		dialogue_delay_timer.start()

	else:
		var next_scene = dialogue_data.story[current_scene].get("transition_to", "")
		if next_scene != "":
			current_scene = next_scene
			load_scene(current_scene)

func _handle_layout(layout_str: String) -> void:
	var layout_parts = layout_str.split("|")
	if layout_parts.size() >= 2:
		var char_pos = layout_parts[0]
		var text_pos = layout_parts[1]

		# Character position
		match char_pos:
			"left_char":
				char_gabriela.position.x = 300
			"right_char":
				char_gabriela.position.x = 950

		# Dialogue panel + button position
		match text_pos:
			"left_text":
				dialog_panel.position.x = 50
				prev_btn.position.x = dialog_panel.position.x + 80
				next_btn.position.x = dialog_panel.position.x + dialog_panel.size.x + 600
			"right_text":
				dialog_panel.position.x = 200
				prev_btn.position.x = dialog_panel.position.x + 75
				next_btn.position.x = dialog_panel.position.x + dialog_panel.size.x + 600

func _on_dialogue_delay_timeout() -> void:
	# Show panel + buttons after delay
	dialog_panel.show()
	prev_btn.show()
	next_btn.show()

	var tween := create_tween()
	tween.tween_property(dialog_panel, "modulate:a", 1.0, 0.3)
	tween.tween_property(prev_btn, "modulate:a", 1.0, 0.3)
	tween.tween_property(next_btn, "modulate:a", 1.0, 0.3)

	tween.finished.connect(func():
		typing_timer.start()
	)

func _on_typing_step() -> void:
	if char_index < full_text.length():
		displayed_text += full_text[char_index]
		dialog_label.text = displayed_text
		char_index += 1
	else:
		typing = false
		typing_timer.stop()

func _on_next_pressed() -> void:
	if typing:
		dialog_label.text = full_text
		typing = false
		typing_timer.stop()
	else:
		idx += 1
		show_line()

func _on_prev_pressed() -> void:
	if typing:
		dialog_label.text = full_text
		typing = false
		typing_timer.stop()
	else:
		idx = max(idx - 1, 0)
		show_line()

func _handle_character_action(action: String) -> void:
	match action:
		"Gabriela":
			char_gabriela.show()
			char_gabriela.play()
		"Teacher":
			char_gabriela.hide()
		_:
			pass
