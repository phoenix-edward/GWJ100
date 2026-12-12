@tool
class_name Breakable
extends RigidBody2D

const TRANSPARENCY_THRESHOLD: float = .5
const POLYGON_SCALE: float = 1.02

@export
var build_polygon: bool = false
@export_range(1,5)
var polygon_definition: float = 3
@export
var breakable_name: StringName
@export
var liftable: bool
@export_range(0, 1000)
var cost: int = 20


@onready 
var polygon_collision: CollisionPolygon2D = $PolygonCollision
@onready
var polygon_mask: Polygon2D = $PolygonMask
@onready
var sprite: Sprite2D = $Sprite2D

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		if build_polygon:
			build_polygon = false
			populate_collision_shape()


func subtract_polgon(polygon: PackedVector2Array) -> void:
	var rotated_polygon := PackedVector2Array()
	
	for point in polygon_collision.polygon:
		var new_point: Vector2 = point.rotated(rotation)
		rotated_polygon.append(new_point)
	
	var polygon_nullable : Variant = Geometry2D.clip_polygons(rotated_polygon, polygon).front()
	if not polygon_nullable:
		return
	
	var poly := PackedVector2Array()
	
	for point in polygon_nullable:
		var new_point: Vector2 = point.rotated(-rotation)
		poly.append(new_point)
	
	polygon_mask.polygon = poly
	polygon_collision.polygon = poly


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
					collision_points.append(point)
	polygon_collision.polygon = Geometry2D.convex_hull(collision_points)
	polygon_mask.polygon = polygon_collision.polygon


func destroy(force: Vector2, ) -> void:
	pass
	
	
func _draw() -> void:
	pass
