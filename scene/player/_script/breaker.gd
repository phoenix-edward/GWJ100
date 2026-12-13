class_name Breaker
extends RayCast2D

const LASER_SPEED := 200
var firing : bool
var laser_updated := false

@onready
var breaker_polygon: CollisionShape2D = $BreakerArea/CollisionPolygon2D
@onready
var breaker_area: Area2D = $BreakerArea
var breakables: Array[Breakable]
@onready
var breaker_line: Line2D = $BreakerLine
@onready
var ray_point: Node2D = $RayPoint
@onready
var laser_sound_player: AudioStreamPlayer2D = $LaserSoundPlayer

func _ready() -> void:
	breaker_area.body_entered.connect(_on_body_entered)
	breaker_area.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	if not breakables.is_empty():
		for breakable in breakables:
			melt(breakable, delta)	
	if firing:
		breaker_line.show()
		target_position = Vector2.RIGHT * 10000
		if is_colliding():
			breaker_area.global_position = get_collision_point()
			breaker_line.points = [ray_point.position, breaker_line.to_local(get_collision_point())]
		else:
			breaker_area.global_position = to_global(target_position)
			breaker_line.points = [ray_point.position, breaker_line.to_local(to_global(target_position))]
		if not laser_sound_player.playing:
			laser_sound_player.play()
	else:
		breaker_area.position = Vector2.ZERO
		breaker_line.hide()
		if laser_sound_player.playing:
			laser_sound_player.stop()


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
		var mouse_event := event as InputEventMouse
		var mouse_position = mouse_event.global_position - get_screen_transform().origin
		var theta: float = mouse_position.angle()
		if theta < PI * (3/4.0) and theta > PI/4.0:
			if theta < PI/2.0:
				theta = PI/4.0
			else:
				theta = PI * (3/4.0)
				
		if theta < 0:
			pass
		rotation = theta


func _on_body_entered(body: PhysicsBody2D) -> void:
	if body is Breakable:
		breakables.append(body)
		

func _on_body_exited(body: PhysicsBody2D) -> void:
	if body is Breakable:
		if body in breakables:
			breakables.erase(body)


func points_from_radius(radius: float, sides: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	var angle_step := TAU / sides
	
	for i in range(sides):
		var current_angle : float = (i * angle_step)
		var point := Vector2.from_angle(current_angle) * radius
		points.append(point)
		
	return points


func melt(breakable: Breakable, delta: float) -> void:
	var points := PackedVector2Array()
	breakable.time_since_melt += delta
	if breakable.time_since_melt >= breakable.melt_speed:
		var polygon = points_from_radius((breaker_polygon.shape as CircleShape2D).radius, 20)
		for point in polygon:
			var new_point: Vector2 = breaker_polygon.global_position - breakable.global_position
			new_point = point.rotated(rotation) + new_point
			points.append(new_point)
		
		breakable.subtract_polgon(points)
