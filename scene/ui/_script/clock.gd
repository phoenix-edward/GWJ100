class_name Clock
extends Label

var _time_remaining: float = 60 * 2.5
var color_changing = false

func _process(delta: float) -> void:
	text = str(int(floor(_time_remaining  / 60.0))) + ":" + (str(int(_time_remaining)%60).pad_zeros(2))
	if _time_remaining > 0:
		_time_remaining -= delta
		_time_remaining = max(_time_remaining,0)
	if _time_remaining < 30:
		var col: Color = Color("1f181c")
		RenderingServer.set_default_clear_color(lerp(Color.DARK_RED, col, _time_remaining / 30.0))
