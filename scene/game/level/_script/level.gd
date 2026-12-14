class_name Level
extends Node2D

var spawn_position: Vector2

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	hide()
