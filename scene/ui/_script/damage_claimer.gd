class_name DamageClaimer
extends Label

var timer: Timer = Timer.new()
var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameState.object_destroyed.connect(_on_object_destroyed)
	timer.timeout.connect(_on_timer_time_out)
	add_child(timer)


func _on_object_destroyed(breakable: Breakable) -> void:
	text = "$" + str(breakable.total_value) + " " + breakable.breakable_name.to_upper() + " DESTROYED!"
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
