@tool
class_name Breakable
extends RigidBody2D

const TRANSPARENCY_THRESHOLD: float = .2
const AREA_THRESHOLD: float = 150
const SPRITE_MATERIAL: ShaderMaterial = preload("res://scene/breakable/_material/breakable_material.tres")
const CHEAP_AUDIO: AudioStream = preload("res://audio/cheap.ogg")
const AVEERAGE_AUDIO: AudioStream = preload("res://audio/average.ogg")
const RICH_AUDIO: AudioStream = preload("res://audio/rich.ogg")
const CASH_EMOTER_SCENE: PackedScene = preload("res://scene/breakable/_packed_scene/cash_emoter.tscn")


@export
var build_polygon: bool = false
@export_range(1,5)
var polygon_definition: float = 1
@export_range(1,2)
var polygon_scale: float = 1.05
@export_range(0.2, 1)
var melt_scale: float = 1
@export_range(0.1,2)
var melt_speed: float = .2
@export_range(0,1)
var destruction_threshold: float = .25
@export
var breakable_name: StringName
@export
var floating: bool
@export_range(0, 1000)
var total_value: int = 20
@export_range(0,1)
var disintegration_pct: float
var queued_for_destruction: bool = false

var time_since_melt: float
var max_size: float
var sub_breakables: Array[Breakable]
var top_breakable: Breakable
var collision_audio_player: AudioStreamPlayer2D
var total_mass: float

@onready 
var polygon_collision: CollisionPolygon2D = $PolygonCollision
@onready
var polygon_mask: Polygon2D = $PolygonMask
@onready
var sprite: Sprite2D = $Sprite2D
var mask_color: Color
var contacted: bool = false
var destroyed_audio_player: AudioStreamPlayer


func  _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 1
	body_entered.connect(_on_collision)
	collision_audio_player = get_node_or_null("CollisionAudioPlayer")
	destroyed_audio_player = get_node_or_null("DestroyedAudioPlayer")
	total_mass = mass
	if not collision_audio_player:
		collision_audio_player = AudioStreamPlayer2D.new()
		collision_audio_player.name = "CollisionAudioPlayer"
		collision_audio_player.stream = load("res://audio/thud.ogg")
		add_child(collision_audio_player)
	if not top_level and not destroyed_audio_player:
		destroyed_audio_player = AudioStreamPlayer.new()
		destroyed_audio_player.name = "DestroyedAudioPlayer"
		add_child(destroyed_audio_player)
		destroyed_audio_player.volume_db = -2
	elif destroyed_audio_player:
		destroyed_audio_player.queue_free()
	if not Engine.is_editor_hint():
	
		disintegration_pct = 0
		max_size = get_polygon_area(polygon_collision.polygon)
		mask_color = Color(randf(), randf(), randf(), 1)
		polygon_mask.color = mask_color
		sprite.material = SPRITE_MATERIAL.duplicate()
		sprite.set_instance_shader_parameter("mask_color", mask_color)
		
		if floating:
			visibility_changed.connect(_on_visibility_changed)


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		disable_mode = CollisionObject2D.DISABLE_MODE_MAKE_STATIC
		process_mode = Node.PROCESS_MODE_DISABLED
	else:
		disable_mode = CollisionObject2D.DISABLE_MODE_REMOVE
		process_mode = Node.PROCESS_MODE_INHERIT


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		if build_polygon:
			build_polygon = false
			populate_collision_shape()
	if disintegration_pct > 0:
		sprite.set_instance_shader_parameter("disintegration_pct", disintegration_pct)


func _on_collision(_body:PhysicsBody2D) -> void:
	contacted = true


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
	
	for point in polygon_collision.polygon:
		var new_point: Vector2 = point.rotated(rotation)
		rotated_polygon.append(new_point)
	
	if not Geometry2D.intersect_polygons(rotated_polygon, polygon):
		return
	
	var polygons: Array = Geometry2D.clip_polygons(rotated_polygon, polygon)
	polygons.sort_custom(func(a,b): return get_polygon_area(a) > get_polygon_area(b))
	
	if not polygons.is_empty() and get_polygon_area(polygons[0]) > AREA_THRESHOLD:
		
		if polygons.size() == 2:
			if Geometry2D.is_polygon_clockwise(polygons[1]):
				print("Clocwise ", name)
				return
		
		var polygon_nullable : Variant = polygons.pop_front()
		assign_polygon(polygon_nullable)
		
		if not polygons.is_empty():
			for new_polygon in polygons:
				var new_area = get_polygon_area(new_polygon)
				
				if new_area < AREA_THRESHOLD:
					continue
				
				var new_breakable: Breakable = duplicate()
				new_breakable.sub_breakables.clear()
				sub_breakables.append(new_breakable)
				new_breakable.top_breakable = top_breakable if top_breakable else self
				get_parent().add_child(new_breakable)
				get_parent().move_child(new_breakable, get_index() + 1)
				new_breakable.assign_polygon(new_polygon)
		
	else:
		if (top_breakable and not top_breakable.queued_for_destruction) or (not top_breakable and not queued_for_destruction):
			claim()
		if top_breakable and not top_breakable.queued_for_destruction:
			top_breakable.destroy()
		elif not top_breakable and not queued_for_destruction:
			destroy()
		return
	
	var area: float = get_total_area() if not top_breakable else top_breakable.get_total_area()
		
	if area/max_size < destruction_threshold:
		if (top_breakable and not top_breakable.queued_for_destruction) or (not top_breakable and not queued_for_destruction):
			claim()
		if top_breakable and not top_breakable.queued_for_destruction:
			top_breakable.destroy()
		elif not top_breakable and not queued_for_destruction:
			destroy()

	
	time_since_melt = 0
	
func get_polygon_centroid(polygon: PackedVector2Array) -> Vector2:
	var centroid := Vector2.ZERO
	var signed_area := 0.0
	var count := polygon.size()
	
	if count == 0:
		return Vector2.ZERO
	if count == 1:
		return polygon[0]
	if count == 2:
		return (polygon[0] + polygon[1]) * 0.5

	for i in range(count):
		var v0 := polygon[i]
		var v1 := polygon[(i + 1) % count]
		var cross := v0.cross(v1)
		signed_area += cross
		centroid += (v0 + v1) * cross

	if is_zero_approx(signed_area):
		return polygon[0]

	signed_area *= 0.5
	centroid /= (6.0 * signed_area)
	return centroid


func claim() -> void:
	var cash_emoter: CashEmoter = CASH_EMOTER_SCENE.instantiate()
	add_child(cash_emoter)
	cash_emoter.top_level = true
	var polygon_center: Vector2 = get_polygon_centroid(polygon_collision.polygon)
	cash_emoter.global_position = global_position + polygon_center + Vector2(0, -32)
	cash_emoter.claim(total_value)


func assign_polygon(polygon: PackedVector2Array) -> void:
	if floating:
		process_mode = Node.PROCESS_MODE_INHERIT
	
	var poly := PackedVector2Array()
	
	for point in polygon:
		var new_point: Vector2 = point.rotated(-rotation)
		poly.append(new_point)
	#poly = Geometry2D.convex_hull(poly)
	polygon_mask.polygon = poly
	polygon_collision.polygon = poly
	mass = (get_polygon_area(poly)/max_size) * total_mass


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var calculated_force: float
	for i in range(get_contact_count()):
		if state.get_contact_impulse(i).length() > calculated_force:
			calculated_force = state.get_contact_impulse(i).length() *.05
	var current_area: float = get_polygon_area(polygon_collision.polygon)
	var current_area_pct: float = (current_area/max_size)
	calculated_force *= mass * current_area_pct
	
	if contacted and calculated_force > 100:
		contacted = false
		collision_audio_player.pitch_scale = clamp(10 - clampf((mass) * current_area_pct, 0,9.99),1.5,14)
		collision_audio_player.volume_db =  - 1 -(collision_audio_player.pitch_scale / 10) - 5
		collision_audio_player.play()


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
					point += sprite.position
					collision_points.append(point)
	var final_points := PackedVector2Array()
	for point: Vector2 in collision_points:
		point += (get_polygon_centroid(collision_points) - point) * (1- polygon_scale)
		final_points.append(point)
	
	polygon_collision.polygon = Geometry2D.convex_hull(final_points)
	polygon_mask.polygon = polygon_collision.polygon


func destroy() -> void:
	queued_for_destruction = true
	
	if total_value < GameState.AVERAGE_VALUE:
		destroyed_audio_player.stream = CHEAP_AUDIO
	elif total_value < GameState.RICH_VALUE:
		destroyed_audio_player.stream = AVEERAGE_AUDIO
	else:
		destroyed_audio_player.stream = RICH_AUDIO
		
	destroyed_audio_player.play()
	
	if "@" in name or "_" in name:
		pass
	
	GameState.current_cash += total_value
	GameState.object_destroyed.emit(self)
	# disintegrate animation
	for breakable: Breakable in sub_breakables:
		if is_instance_valid(breakable):
			breakable.disintegrete()
	disintegrete()


func disintegrete() -> void:
	
	for breakable: Breakable in sub_breakables:
		if is_instance_valid(breakable):
			breakable.disintegrete()
	
	set_collision_layer_value(1, false)
	set_collision_layer_value(2, false)
	if not $AnimationPlayer.is_playing():
		$AnimationPlayer.play("disintegrate")
		if not $AnimationPlayer.animation_finished.is_connected(_on_disintegration_complete):
			$AnimationPlayer.animation_finished.connect(_on_disintegration_complete)


func _on_disintegration_complete(_anim: String) -> void:
	queue_free()


func get_total_area() -> float:
	var area: float = get_polygon_area(polygon_collision.polygon)
	
	for breakable:Breakable in sub_breakables:
		area += breakable.get_total_area()
	
	return area


func _draw() -> void:
	pass
