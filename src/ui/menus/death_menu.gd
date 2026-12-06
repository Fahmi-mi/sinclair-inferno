extends Control

@onready var path_to_main_menu : String = "res://src/ui/menus/main_menu.tscn"
@onready var path_to_main_game : String = "res://src/world/battle_test.tscn"

func _ready() -> void:
	SoundManager.play_lose_bgm()

func _on_retry_button_pressed() -> void:
	GameManagement.start_new_run()
	SceneTransition.change_scene(path_to_main_game)


func _on_main_menu_button_pressed() -> void:
	SceneTransition.change_scene(path_to_main_menu)
