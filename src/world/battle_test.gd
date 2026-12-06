extends Node2D

@onready var turn_manager: TurnManager = $TurnManager
@onready var enemy_manager: EnemyManager = $EnemyManager
@onready var player_entity: PlayerEntity = $PlayerEntity
@onready var battle_hud: Control = $CanvasLayer/BattleHUD
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export_file("*.tscn") var purified_scene: String = "res://src/ui/transitions/purified_scene.tscn"
@export_file("*.tscn") var dead_scene: String = "res://src/ui/menus/death_menu.tscn"
@export_file("*.tscn") var outro_scene: String = "res://src/ui/outro_scene.tscn"

var _run_completed: bool = false
var _game_entered: bool = true
var _transitioning: bool = false

func _ready() -> void:
	GameManagement.current_state = GameManagement.GameState.IN_BATTLE
	
	battle_hud.continue_pressed.connect(_on_continue_pressed)
	EventBus.on_battle_ended.connect(transition_scene)
	if enemy_manager.current_enemy == null:
		_run_completed = true
		battle_hud.set_enemy_name("ALL ENEMIES DEFEATED")
		EventBus.on_battle_ended.emit(true)
		return
		
	if enemy_manager.current_enemy_data != null:
		battle_hud.set_enemy_name(enemy_manager.current_enemy_data.entity_name)
		if enemy_manager.current_enemy_data.background_texture != null:
			$Background.texture = enemy_manager.current_enemy_data.background_texture
			
	SoundManager.play_gameplay_bgm(false)
	var enemies: Array[EnemyEntity] = [enemy_manager.current_enemy]
	turn_manager.start_battle(player_entity, enemies)
	
func _on_continue_pressed() -> void:
	if _run_completed:
		GameManagement.start_new_run()
	elif GameManagement.current_state == GameManagement.GameState.VICTORY:
		if enemy_manager.current_enemy_data != null:
			SaveMangement.add_defeated_enemy(enemy_manager.current_enemy_data.entity_id)
		GameManagement.current_stage += 1
		enemy_manager.clear_saved_enemy()
	else:
		GameManagement.start_new_run()
		enemy_manager.clear_saved_enemy()
		
	get_tree().reload_current_scene()

func transition_scene(won: bool) -> void:
	if _transitioning:
		return
	_transitioning = true
	animation_player.play_backwards("A_EnterFight")
	
	await animation_player.animation_finished
	switch_scene(won)

func switch_scene(won: bool):
	if enemy_manager.current_enemy_data != null:
		SaveMangement.set_tutorial_done(true)
	if won:
		if enemy_manager.current_enemy_data != null:
			SaveMangement.add_defeated_enemy(enemy_manager.current_enemy_data.entity_id)
		enemy_manager.clear_saved_enemy()
		if enemy_manager.choose_enemy() == null:
			SoundManager.stop_bgm()
			GameManagement.start_new_run()
			SceneTransition.change_scene(outro_scene)
		else:
			SoundManager.play_stage_change()
			SceneTransition.change_scene(purified_scene)
	else:
		SoundManager.stop_bgm()
		GameManagement.start_new_run()
		enemy_manager.clear_saved_enemy()
		SceneTransition.change_scene(dead_scene)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if _game_entered:
		_game_entered = false
		EventBus.on_game_entered.emit()
		
