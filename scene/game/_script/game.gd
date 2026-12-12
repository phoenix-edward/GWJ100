extends Node

@onready
var level_viewport: Viewport = %LevelViewport
@onready
var breakable_viewport: Viewport = %BreakableViewport

func _ready() -> void:
	breakable_viewport.world_2d = level_viewport.world_2d
	
	
func _process(_delta: float) -> void:
	RenderingServer.global_shader_parameter_set("breakable_texture", breakable_viewport.get_texture())
	breakable_viewport.get_camera_2d().global_position = level_viewport.get_camera_2d().global_position
