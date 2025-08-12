extends TextureButton

var timer := 0.0
var appear_time := 2.0

func _ready():
	visible = false
	modulate.a = 0  # Start fully transparent
	await get_tree().create_timer(appear_time).timeout  # Wait for delay
	visible = true
	# Create fade-in tween
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 1.0)  # Fade alpha to 1 in 1 second

func _process(delta):
	timer += delta
	if timer >= appear_time:
		visible = true
