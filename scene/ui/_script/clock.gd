class_name Clock
extends Label

var _time_remaining: float = 60 * 2.5

func _process(delta: float) -> void:
	text = str(int(floor(_time_remaining  / 60.0))) + ":" + (str(int(_time_remaining)%60).pad_zeros(2))
	if _time_remaining > 0:
		_time_remaining -= delta
		_time_remaining = max(_time_remaining,0)
