class_name Clock
extends Label

signal game_completed

var _time_remaining: float = 60 * 2.5
var vignette_started := false

@onready
var anim_player: AnimationPlayer = $AnimationPlayer
@onready
var end_screen: TextureRect = $"../../EndScreen"
@onready
var rank_label: RichTextLabel = $"../../EndScreen/RankLabel"
@onready
var pip_player: AudioStreamPlayer = $PipPlayer
var counting := false
var rank_text: String
var count_amount : int = 0
var pip_value: int = 0
var force_update := true

func _ready() -> void:
	end_screen.hide()
	anim_player.play("RESET")


func _process(delta: float) -> void:
	text = str(int(floor(_time_remaining  / 60.0))) + ":" + (str(int(_time_remaining)%60).pad_zeros(2))
	if _time_remaining > 0:
		_time_remaining -= delta
		_time_remaining = max(_time_remaining,0)
	else:
		game_completed.emit()
	
	
	if _time_remaining < 10 and not vignette_started:
		anim_player.play("vignette")
		vignette_started = true
		anim_player.animation_finished.connect(_on_vignette_complete)
	if counting:
		if count_amount < GameState.current_cash or force_update:
			force_update = false
			count_amount += 10
			count_amount = min(count_amount, GameState.current_cash)
			var rank: String = "PEST"
			if count_amount < 1000:
				rank = "PEST"
			elif count_amount < 2000:
				rank = "JERK"
			elif count_amount < 4000:
				rank = "MENACE"
			elif count_amount < 6000:
				rank = "MANIAC"
			else:
				rank = "NIGHTMARE"

			if count_amount > 1000 and pip_value < 1:
				pip_value += 1
				pip_player.play()
			elif count_amount > 2000 and pip_value < 2:
				pip_value += 1
				pip_player.play()
				pip_player.pitch_scale += .5
			elif count_amount > 4000 and pip_value < 3:
				pip_value += 1
				pip_player.play()
				pip_player.pitch_scale += .5
			elif count_amount > 6000 and pip_value < 4:
				pip_value += 1
				pip_player.play()
				pip_player.pitch_scale += .5
			
			rank_label.text = rank_text.replace("RANK", rank)
			rank_label.text = rank_label.text.replace("AMOUNT", "$" + str(count_amount))
		else:
			if $AudioStreamPlayer.playing:
				$AudioStreamPlayer.stop()
				$"../../EndScreen/ButtonContainer".show()
				$"../../EndScreen/ButtonContainer/PlayAgainButton".disabled = false
				$"../../EndScreen/ButtonContainer/ReturnToTitleButton".disabled = false

func _on_vignette_complete(_anim: String) -> void:
	$AudioStreamPlayer.play()
	get_parent().hide()
	end_screen.show()
	rank_text = rank_label.text
	counting = true
	


func _on_play_again_button_pressed() -> void:
	get_tree().reload_current_scene()
	



func _on_return_to_title_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/title_screen/title_screen.tscn")
