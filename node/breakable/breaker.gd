class_name Breaker
extends Area2D

@export_range(0,1)
var melt_frequency: float = 0.2

var _time_since_melt : float = 0

@onready
var collision_polygon: CollisionPolygon2D = $CollisionPolygon2D
var breakables: Array[Breakable]

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	if not breakables.is_empty():
		if _time_since_melt > melt_frequency:
			_time_since_melt = 0
			melt()

		_time_since_melt += delta
	else:
		_time_since_melt = 0

func _on_body_entered(body: PhysicsBody2D) -> void:
	if body is Breakable:
		breakables.append(body)
		

func _on_body_exited(body: PhysicsBody2D) -> void:
	if body is Breakable:
		if body in breakables:
			breakables.erase(body)


func melt() -> void:
	for breakable: Breakable in breakables:
		var points := PackedVector2Array()
		
		for point in collision_polygon.polygon:
			var offset: Vector2 = global_position - breakable.global_position
			offset = offset.rotated(rotation)
			var new_point: Vector2 = point + offset
			points.append(new_point)
		
		breakable.subtract_polgon(points)
