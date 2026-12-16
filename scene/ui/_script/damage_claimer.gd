class_name DamageClaimer
extends RichTextLabel

var timer: Timer = Timer.new()
var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameState.object_destroyed.connect(_on_object_destroyed)
	timer.timeout.connect(_on_timer_time_out)
	add_child(timer)


func _on_object_destroyed(breakable: Breakable) -> void:
	var color: String = "red"
	if breakable.total_value >= 200:
		color = "green"
	elif breakable.total_value >= 100:
		color = "yellow"
	
	text = "[color=" + color +"]$" + str(breakable.total_value) + "[/color] " + breakable.breakable_name.to_upper() + " DESTROYED!"
	timer.start(1)
	show()
	if tween and tween.is_running():
		tween.stop()
		self_modulate.a = 1


func _on_timer_time_out() -> void:
	tween = get_tree().create_tween()
	tween.finished.connect(hide)
	tween.tween_property(self, "self_modulate:a", 0, 1)
	tween.play()
