extends CharacterBody2D

@export var speed := 100
@export var gravity := 700
@export var jump_force := -300
@export var ground_y := 520.0

@onready var sprite = $Gabriela

func _ready():
	sprite.play("gabriela")

func _physics_process(delta: float) -> void:
	var input_dir = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	velocity.x = input_dir * speed

	# Flip sprite depending on direction
	if input_dir != 0:
		sprite.flip_h = input_dir < 0

	# Apply gravity
	if position.y < ground_y:
		velocity.y += gravity * delta
	else:
		# Land exactly on ground
		position.y = ground_y
		velocity.y = 0
		# Jump when pressing Space (ui_accept)
		if Input.is_action_just_pressed("ui_accept"):
			velocity.y = jump_force

	move_and_slide()
