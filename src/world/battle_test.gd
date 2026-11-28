extends Node2D

@onready var turn_manager: TurnManager = $TurnManager
@onready var player_entity: PlayerEntity = $PlayerEntity
@onready var enemy_entity: EnemyEntity = $EnemyEntity
@onready var battle_hud: Control = $CanvasLayer/BattleHUD

func _ready() -> void:
	if GameManagement.player_current_hp < 0:
		GameManagement.start_new_run()
		
	if enemy_entity.default_stats != null:
		battle_hud.set_enemy_name(enemy_entity.default_stats.entity_name)
		
	battle_hud.attack_pressed.connect(func() -> void: turn_manager.request_player_action("attack"))
	battle_hud.defend_pressed.connect(func() -> void: turn_manager.request_player_action("defend"))
	battle_hud.end_turn_pressed.connect(func() -> void: turn_manager.request_end_turn())
	battle_hud.continue_pressed.connect(_on_continue_pressed)
	
	var enemies: Array[EnemyEntity] = [enemy_entity]
	turn_manager.start_battle(player_entity, enemies)
	
func _on_continue_pressed() -> void:
	if GameManagement.current_state == GameManagement.GameState.VICTORY:
		GameManagement.current_stage += 1
	else:
		GameManagement.start_new_run()
		
	get_tree().reload_current_scene()
