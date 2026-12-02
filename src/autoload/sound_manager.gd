extends Control

func random_pitch() -> float:
	return randf_range(0.9, 1.1)

func play_turn_changes():
	#$TurnChanges.pitch_scale = random_pitch()
	$TurnChanges.play()

func player_take_damage():
	$TurnChanges.pitch_scale = random_pitch()
	$TakeDamage.play()
