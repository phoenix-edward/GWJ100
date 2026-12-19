extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$ColorRect.hide()
	$Background.hide()
	$Intro.show()
	$AnimationPlayer.play("transition_in")
	await get_tree().create_timer(12).timeout
	$AudioStreamPlayer.play()
	$AnimationPlayer.play("transition")
	await $AnimationPlayer.animation_finished
	$Background.show()
	$Intro.hide()
	$AnimationPlayer.play("transition_in")


func _on_button_pressed() -> void:
	$AudioStreamPlayer.play()
	$AnimationPlayer.play("transition")
	await $AnimationPlayer.animation_finished
	$Background.hide()
	$ColorRect.show()
	$AnimationPlayer.play("transition_in")
	await get_tree().create_timer(12).timeout
	$AnimationPlayer.play("transition")
	await  $AnimationPlayer.animation_finished
	get_tree().change_scene_to_file("res://scene/game/game.tscn")
