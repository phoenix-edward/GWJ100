extends Label

const lines : Dictionary[StringName, String] = {
	"welcome sign" : "Welcome this bozos!",
	"trophy": "Number one workplace in hell!",
	"corpo sign": "more like work to death!",
	"computer": "no more boring emails, shannon!",
	"laptop": "they never bought me a nice laptop!",
	"fern": "i hated watering that damn thing!",
	"retirement sign": "$%*! you, ned!",
	"vending machine": "they never had any rocket chips!",
	"hand wash sign": "i'll wash my hands in your tears!",
	"white board": "measure this, quant nerds!",
	"portrait": "not workplace appropriate!",
	"bust": "i hate your stupid face!"
}

var lines_said: Array[StringName]
var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameState.object_destroyed.connect(_on_object_destroyed)
	GameState.door_area_entered.connect(_on_door_area_entered)
	GameState.door_area_exited.connect(_on_door_area_exited)


func _on_door_area_entered(door: Door) -> void:
	if tween:
		tween.kill()
	modulate.a = 1
	text = "RIGHT CLICK TO GO TO " + door.next_level.to_upper()
	visible_characters = len(text)


func _on_door_area_exited() -> void:
	if not tween or not tween.is_running():
		modulate.a = 0


func _on_object_destroyed(breakable: Breakable) -> void:
	if breakable.breakable_name.to_lower() in lines and not breakable.breakable_name in lines_said:
		visible_characters = 0
		modulate.a = 1
		text = lines[breakable.breakable_name.to_lower()].to_upper()
		lines_said.append(breakable.breakable_name)
		if tween:
			tween.kill()
		tween = get_tree().create_tween()
		tween.tween_property(self, "visible_characters", len(text), len(text)*.05)
		tween.tween_await(get_tree().create_timer(3).timeout)
		tween.tween_property(self, "modulate:a", 0, 1)
		tween.play()
