extends Control

@onready var path_to_ending_scene: String = "res://src/ui/menus/ending_menu.tscn"

func _ready() -> void:
	SoundManager.stop_bgm()

func _on_video_stream_player_finished() -> void:
	SceneTransition.change_scene(path_to_ending_scene)
