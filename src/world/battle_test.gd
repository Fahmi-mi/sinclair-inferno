extends Node2D

@onready var turn_manager: TurnManager = $TurnManager
@onready var enemy_manager: EnemyManager = $EnemyManager
@onready var player_entity: PlayerEntity = $PlayerEntity
@onready var battle_hud: Control = $CanvasLayer/BattleHUD

func _ready() -> void:
	if GameManagement.player_current_hp < 0:
		GameManagement.start_new_run()
		
	if enemy_manager.current_enemy_data != null:
		battle_hud.set_enemy_name(enemy_manager.current_enemy_data.entity_name)
		
	battle_hud.end_turn_pressed.connect(func() -> void: turn_manager.request_end_turn())
	battle_hud.continue_pressed.connect(_on_continue_pressed)
	
	var enemies: Array[EnemyEntity] = []
	if enemy_manager.current_enemy != null:
		enemies.append(enemy_manager.current_enemy)
	turn_manager.start_battle(player_entity, enemies)
	
func _on_continue_pressed() -> void:
	if GameManagement.current_state == GameManagement.GameState.VICTORY:
		GameManagement.current_stage += 1
		enemy_manager.clear_saved_enemy()
	else:
		GameManagement.start_new_run()
		enemy_manager.clear_saved_enemy()
		
	get_tree().reload_current_scene()
