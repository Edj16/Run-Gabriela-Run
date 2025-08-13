extends Control

@export var flash_time := 0.5  # time to fade in/out
@export var hold_time := 0.2   # time at full opacity
var target_scene := ""

func start_flash_transition(next_scene_path: String) -> void:
	target_scene = next_scene_path

	$FlashRect.size = Vector2(1500, 800)  # full scene size
	$FlashRect.position = Vector2.ZERO
	$FlashRect.show()
	$FlashRect.modulate.a = 0.0

	# Prepare tween
	var tween = create_tween()

	# Fade in while cycling rainbow colors
	var steps := 6
	for i in range(steps):
		var color := Color.from_hsv(float(i)/steps, 1, 1)
		tween.tween_property(
			$FlashRect,
			"modulate",
			color,
			flash_time / steps
		)

	tween.tween_property($FlashRect, "modulate:a", 1.0, flash_time)

	# Hold at full opacity
	tween.tween_interval(hold_time)

	# Fade out while cycling rainbow colors again
	for i in range(steps):
		var color := Color.from_hsv(float(i)/steps, 1, 1)
		tween.tween_property(
			$FlashRect,
			"modulate",
			color,
			flash_time / steps
		)

	tween.tween_property($FlashRect, "modulate:a", 0.0, flash_time)

	# When done, load next scene
	tween.tween_callback(_on_flash_finished)

func _on_flash_finished():
	if target_scene != "":
		get_tree().change_scene_to_file(target_scene)
