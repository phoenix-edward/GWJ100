@tool
class_name Breakable
extends RigidBody2D

const TRANSPARENCY_THRESHOLD: float = .5
const POLYGON_SCALE: float = 1.02
const SPRITE_MATERIAL: ShaderMaterial = preload("res://scene/breakable/_material/breakable_material.tres")

@export
var build_polygon: bool = false
@export_range(1,5)
var polygon_definition: float = 1
@export_range(0,5)
var melt_speed: float = .5
@export_range(0,1)
var destruction_threshold: float = .1
@export
var breakable_name: StringName
@export
var floating: bool
@export_range(0, 1000)
var total_value: int = 20

var time_since_melt: float
var max_size: float

@onready 
var polygon_collision: CollisionPolygon2D = $PolygonCollision
@onready
var polygon_mask: Polygon2D = $PolygonMask
@onready
var sprite: Sprite2D = $Sprite2D
var mask_color: Color

var current_value: int:
	get:
		return round(total_value * (get_polygon_area(polygon_collision.polygon)/max_size))


func  _ready() -> void:
	if not Engine.is_editor_hint():
		if floating:
			disable_mode = CollisionObject2D.DISABLE_MODE_MAKE_STATIC
			process_mode = Node.PROCESS_MODE_DISABLED
		
		max_size = get_polygon_area(polygon_collision.polygon)
		mask_color = Color(randf(), randf(), randf(), 1)
		polygon_mask.color = mask_color
		sprite.material = SPRITE_MATERIAL.duplicate()
		sprite.set_instance_shader_parameter("mask_color", mask_color)

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		if build_polygon:
			build_polygon = false
			populate_collision_shape()


func get_polygon_area(points: PackedVector2Array) -> float:
	var n := points.size()
	if n < 3:
		return 0.0
	
	var area := 0.0
	for i in range(n):
		var curr := points[i]
		var next := points[(i + 1) % n]
		area += curr.cross(next)
	
	return abs(area) * 0.5


func subtract_polgon(polygon: PackedVector2Array) -> void:
	var rotated_polygon := PackedVector2Array()
	var start_value: int = current_value
	var end_value: int = 0
	
	for point in polygon_collision.polygon:
		var new_point: Vector2 = point.rotated(rotation)
		rotated_polygon.append(new_point)
	var polygons: Array = Geometry2D.clip_polygons(rotated_polygon, polygon)
	
	if not polygons.is_empty():
		var polygon_nullable : Variant = polygons.pop_front()
		var polygon_area: float = get_polygon_area(polygon_nullable)
		assign_polygon(polygon_nullable)
		end_value += round(total_value * (polygon_area/max_size))
		
		if not polygons.is_empty():
			for new_polygon in polygons:
				var new_breakable: Breakable = duplicate()
				var new_area: float = get_polygon_area(new_polygon)
				var new_value : int = round(total_value * (new_area/max_size))
				end_value += new_value
				new_breakable.total_value = new_value
				get_parent().add_child(new_breakable)
				new_breakable.assign_polygon(new_polygon)
				new_breakable.max_size = new_area

		var earned_value = start_value - end_value
		if not is_queued_for_deletion():
			GameState.current_cash += earned_value
	else:
		destroy()
	time_since_melt = 0


func assign_polygon(polygon: PackedVector2Array) -> void:
	if floating:
		process_mode = Node.PROCESS_MODE_ALWAYS
	
	var poly := PackedVector2Array()
	
	for point in polygon:
		var new_point: Vector2 = point.rotated(-rotation)
		poly.append(new_point)
	
	polygon_mask.polygon = poly
	polygon_collision.polygon = poly
	if get_polygon_area(polygon_collision.polygon)/max_size <= destruction_threshold:
		destroy()


func populate_collision_shape() -> void:
	var img: Image = sprite.texture.get_image()
	var collision_points := PackedVector2Array()
	for y: int in range(0,img.get_height(),polygon_definition):
		for x: int in range(0,img.get_width(),polygon_definition):
			var pix: bool = (img.get_pixel(x,y).a >= .5)
			
			if pix:
				var empty_up: bool = true
				var empty_down: bool = true
				var empty_left: bool = true
				var empty_right: bool = true
				
				if y > 0:
					empty_up = (img.get_pixel(x,y-1).a >= TRANSPARENCY_THRESHOLD) 
				if y + 1 < img.get_width():
					empty_down = (img.get_pixel(x,y+1).a >= TRANSPARENCY_THRESHOLD) 
				if x > 0:
					empty_left = (img.get_pixel(x-1, y).a >= TRANSPARENCY_THRESHOLD)
				if x + 1 < img.get_width():
					empty_right = (img.get_pixel(x+1,y).a >= TRANSPARENCY_THRESHOLD)
				
				if empty_up or empty_down or empty_left or empty_left or empty_right:
					var point := Vector2(x,y) - Vector2(img.get_width()/2.0, img.get_height()/2.0)
					#scale polygons slightly
					point *= POLYGON_SCALE
					point += sprite.position
					collision_points.append(point)
	polygon_collision.polygon = Geometry2D.convex_hull(collision_points)
	polygon_mask.polygon = polygon_collision.polygon


func destroy() -> void:
	GameState.current_cash += current_value
	# disintegrate animation
	queue_free()
	

func _draw() -> void:
	pass
