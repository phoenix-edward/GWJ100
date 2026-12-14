class_name Door
extends Area2D

@export
var next_level: String
@export
var spawn_position: float

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	
func _on_body_entered(body: PhysicsBody2D) -> void:
	if body is Player:
		GameState.door_area_entered.emit(self)


func _on_body_exited(body: PhysicsBody2D) -> void:
	if body is Player:
		GameState.door_area_exited.emit()
