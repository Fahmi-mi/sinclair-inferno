class_name TurnManager
extends Node

enum TurnOwner {
	PLAYER,
	ENEMY
}

@onready var state_machine: TurnStateMachine = $TurnStateMachine

var player: PlayerEntity
var enemies: Array[EnemyEntity] = []
var current_owner: TurnOwner = TurnOwner.PLAYER
var pending_action: Dictionary = {}
var active_enemy_index: int = 0

func _ready() -> void:
	if not EventBus.on_action_requested.is_connected(_on_action_requested):
		EventBus.on_action_requested.connect(_on_action_requested)
	if not EventBus.on_card_requested.is_connected(_on_card_requested):
		EventBus.on_card_requested.connect(_on_card_requested)
	if not EventBus.on_end_turn_requested.is_connected(request_end_turn):
		EventBus.on_end_turn_requested.connect(request_end_turn)

func _on_action_requested(action_id: String) -> void:
	request_player_action(action_id)

func _on_card_requested(card_data: CardData) -> void:
	if card_data == null or card_data.id.is_empty():
		return
	request_player_action(card_data.id, null, card_data)

func start_battle(battle_player: PlayerEntity, battle_enemies: Array[EnemyEntity]) -> void:
	player = battle_player
	enemies = battle_enemies
	pending_action.clear()
	active_enemy_index = 0
	state_machine.init(self)

func request_player_action(action_type: String, target: BaseEntity = null, card_data: CardData = null) -> void:
	if state_machine.current_state == null:
		return
		
	var resolved_target := target
	if resolved_target == null:
		resolved_target = get_first_alive_enemy()
		
	state_machine.current_state.handle_player_action(action_type, resolved_target, card_data)
	
func request_end_turn() -> void:
	if state_machine.current_state != null:
		state_machine.current_state.handle_end_turn()
		SoundManager.play_turn_changes()
		
func begin_player_phase() -> void:
	current_owner = TurnOwner.PLAYER
	if player != null and player.is_alive():
		player.reset_turn_modifiers()
		player.process_turn_statuses()
		player.tick_cooldowns()
	EventBus.on_turn_started.emit(true)

func end_player_phase() -> void:
	if player != null and player.is_alive():
		player.process_end_turn_statuses()

func begin_enemy_phase() -> void:
	current_owner = TurnOwner.ENEMY
	active_enemy_index = 0
	for enemy in get_alive_enemies():
		enemy.reset_turn_modifiers()
		enemy.process_turn_statuses()
		enemy.tick_cooldowns()
		if enemy.is_alive():
			enemy.on_turn_start(player)
		
	EventBus.on_turn_started.emit(false)

func end_enemy_phase() -> void:
	for enemy in get_alive_enemies():
		enemy.process_end_turn_statuses()
	
func get_alive_enemies() -> Array[EnemyEntity]:
	var alive: Array[EnemyEntity] = []
	for enemy in enemies:
		if enemy != null and enemy.is_alive():
			alive.append(enemy)
			
	return alive
	
func get_first_alive_enemy() -> EnemyEntity:
	for enemy in enemies:
		if enemy != null and enemy.is_alive():
			return enemy
			
	return null
