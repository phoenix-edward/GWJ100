extends Label

const lines : Dictionary[StringName, String] = {
	"welcome sign" : "Welcome this bozos!",
	"trophy": "Number one workplace in hell!",
	"corpo sign": "more like work to death!",
	"computer": "no more boring emails, shannon!"
}

var lines_said: Array[StringName]
var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameState.object_destroyed.connect(_on_object_destroyed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_object_destroyed(breakable: Breakable) -> void:
	if breakable.breakable_name.to_lower() in lines and not breakable.breakable_name in lines_said:
		modulate.a = 1
		text = lines[breakable.breakable_name.to_lower()].to_upper()
		lines_said.append(breakable.breakable_name)
		if tween:
			tween.kill()
		tween = get_tree().create_tween()
		tween.tween_await(get_tree().create_timer(3).timeout)
		tween.tween_property(self, "modulate:a", 0, 1)
		tween.play()
