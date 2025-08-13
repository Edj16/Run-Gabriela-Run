extends Control

func _ready():
	#menu player animation
	$titleMenu/AnimationPlayer.play("menu")
	$titleMenu/AnimationPlayer.animation_finished.connect(_on_animation_finished)
	$AnimatedSprite2D.hide()
	
#animation functions
func _on_animation_finished(anim_name):
	if anim_name == "menu":
		$titleMenu/AnimationPlayer.play("bounce")
		$AnimatedSprite2D.show()
		$AnimatedSprite2D.play()	

#button functionsj-
func _on_Start_pressed():
	get_tree().change_scene_to_file("res://game_panel.tscn")
	
