# GameState
extends Node

const AVERAGE_VALUE: float = 100
const RICH_VALUE: float = 200

var current_cash: int

@warning_ignore("unused_signal")
signal object_destroyed(breakable: Breakable)
@warning_ignore("unused_signal")
signal door_area_entered(door: Door)
@warning_ignore("unused_signal")
signal door_area_exited()
