class_name Breaker
extends Node2D

const LASER_SPEED := 200
var firing : bool

@onready
var breaker_polygon: CollisionPolygon2D = $BreakerBody/BreakerArea/CollisionPolygon2D
@onready
var breaker_area: Area2D = $BreakerBody/BreakerArea
@onready
var breaker_body: CharacterBody2D = $BreakerBody
var breakables: Array[Breakable]

func _ready() -> void:
	breaker_area.body_entered.connect(_on_body_entered)
	breaker_area.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	if not breakables.is_empty():
		for breakable in breakables:
			melt(breakable, delta)	
	if firing:
		breaker_body.move_and_collide(Vector2.RIGHT.rotated(rotation) * LASER_SPEED)
	else:
		breaker_body.position = Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var input_mouse_event := event as InputEventMouseButton
		if input_mouse_event.pressed:
			firing = true
			breaker_area.monitoring = true
		else:
			firing = false
			breaker_area.monitoring = false
	elif event is InputEventMouse:
		if firing:
			var mouse_event := event as InputEventMouse
			var mouse_position = mouse_event.global_position - get_screen_transform().origin + breaker_polygon.position
			var theta: float = mouse_position.angle()
			if theta < PI * (3/4.0) and theta > PI/4.0:
				if theta < PI/2.0:
					theta = PI/4.0
				else:
					theta = PI * (3/4.0)
			rotation = theta


func _on_body_entered(body: PhysicsBody2D) -> void:
	if body is Breakable:
		breakables.append(body)
		

func _on_body_exited(body: PhysicsBody2D) -> void:
	if body is Breakable:
		if body in breakables:
			breakables.erase(body)


func melt(breakable: Breakable, delta: float) -> void:
	var points := PackedVector2Array()
	breakable.time_since_melt += delta
	if breakable.time_since_melt >= breakable.melt_speed:
		for point in breaker_polygon.polygon:
			var new_point: Vector2 = breaker_area.global_position - breakable.global_position
			new_point = point.rotated(rotation) + new_point
			points.append(new_point)
		
		breakable.subtract_polgon(points)
