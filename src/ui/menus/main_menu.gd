extends Control

@onready var path_to_main_game: String = "res://src/world/battle_test.tscn"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SoundManager.play_main_menu_bgm()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_button_pressed() -> void:
	SoundManager.stop_main_menu_bgm()
	GameManagement.start_new_run()
	SceneTransition.change_scene(path_to_main_game)
