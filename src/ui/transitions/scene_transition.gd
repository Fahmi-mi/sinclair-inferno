extends CanvasLayer

func change_scene(target: String):
	$AnimationPlayer.play("A_FadeIn")
	await $AnimationPlayer.animation_finished
	get_tree().change_scene_to_file(target)
	$AnimationPlayer.play_backwards("A_FadeIn")
