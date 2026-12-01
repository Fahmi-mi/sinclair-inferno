extends Node2D

@onready var turn_manager: TurnManager = $TurnManager
@onready var enemy_manager: EnemyManager = $EnemyManager
@onready var player_entity: PlayerEntity = $PlayerEntity
@onready var battle_hud: Control = $CanvasLayer/BattleHUD

var _run_completed: bool = false

func _ready() -> void:
	GameManagement.current_state = GameManagement.GameState.IN_BATTLE
	
	battle_hud.continue_pressed.connect(_on_continue_pressed)
	
	if enemy_manager.current_enemy == null:
		_run_completed = true
		battle_hud.set_enemy_name("ALL ENEMIES DEFEATED")
		EventBus.on_battle_ended.emit(true)
		return
		
	if enemy_manager.current_enemy_data != null:
		battle_hud.set_enemy_name(enemy_manager.current_enemy_data.entity_name)
		if enemy_manager.current_enemy_data.background_texture != null:
			$Background.texture = enemy_manager.current_enemy_data.background_texture
			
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
