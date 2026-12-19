class_name CashEmoter
extends Node2D

func claim(value: float) -> void:
	if value < GameState.AVERAGE_VALUE:
		$Label.text = "$"
		$Label.modulate = Color.RED
	elif value < GameState.RICH_VALUE:
		$Label.text = "$$"
		$Label.modulate = Color.YELLOW
	else:
		$Label.text = "$$$"
		$Label.modulate = Color.GREEN
	$Label.text = "$" + str(int(value))
	
	$AnimationPlayer.play("Claim")
