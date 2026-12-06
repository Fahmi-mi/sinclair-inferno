extends Control

@onready var path_to_main_game: String = "res://src/world/battle_test.tscn"

func _ready() -> void:
	SoundManager.stop_bgm()

func _on_video_stream_player_finished() -> void:
	SceneTransition.change_scene(path_to_main_game)
