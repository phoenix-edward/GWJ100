class_name Game
extends Node

@onready
var level_viewport: Viewport = %LevelViewport
@onready
var breakable_viewport: Viewport = %BreakableViewport
var active_door: Door
@export
var current_level: Level
var current_player: Player

func _ready() -> void:
	GameState.current_cash = 0
	$CanvasLayer/MarginContainer/Clock.game_completed.connect(_on_game_completed)
	breakable_viewport.world_2d = level_viewport.world_2d
	current_level.process_mode = Node.PROCESS_MODE_INHERIT
	current_level.show()
	for node: Node in level_viewport.get_tree().get_nodes_in_group("player"):
		if current_level.is_ancestor_of(node):
			current_player = node as Player
			current_player.cam.make_current()
			current_player.listener.make_current()
			
	GameState.door_area_entered.connect(_on_door_entered)
	GameState.door_area_exited.connect(_on_door_exited)
	breakable_viewport.get_camera_2d().global_position = level_viewport.get_camera_2d().global_position
	level_viewport.get_camera_2d().drag_horizontal_offset = .001
	breakable_viewport.get_camera_2d().drag_horizontal_offset = .001


func _on_game_completed() -> void:
	level_viewport.process_mode = Node.PROCESS_MODE_DISABLED


func _process(_delta: float) -> void:
	RenderingServer.global_shader_parameter_set("breakable_texture", breakable_viewport.get_texture())
	breakable_viewport.get_camera_2d().global_position = level_viewport.get_camera_2d().global_position


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.is_echo():
		var input_mouse_button_event := event as InputEventMouseButton
		if input_mouse_button_event.pressed and input_mouse_button_event.button_index == MouseButton.MOUSE_BUTTON_RIGHT:
			if active_door:
				load_next_level()


func _on_door_entered(door: Door) -> void:
	active_door = door
	
	
func _on_door_exited() -> void:
	active_door = null


func load_next_level() -> void:
	var next_level: Level = level_viewport.get_node(active_door.next_level)
	for node: Node in level_viewport.get_tree().get_nodes_in_group("player"):
		if next_level.is_ancestor_of(node):
			current_player.listener.clear_current()
			current_player = node as Player
			current_player.listener.make_current()
			current_player.global_position.x = active_door.spawn_position
			current_player.cam.make_current()
			breakable_viewport.get_camera_2d().global_position = current_player.cam.global_position
			#dumb godot bug where if you assign the last set value to the offset it won't update
			#hence a really small random float
			current_player.cam.drag_horizontal_offset = randf() * .001
			breakable_viewport.get_camera_2d().drag_horizontal_offset = randf() * .001
	current_level.process_mode = Node.PROCESS_MODE_DISABLED
	current_level.hide()
	next_level.show()
	next_level.process_mode = Node.PROCESS_MODE_INHERIT
	current_level = next_level
