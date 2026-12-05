extends Node

enum GameState {
	MENU,
	IN_BATTLE,
	PAUSED,
	VICTORY,
	GAME_OVER
}

enum StateCard {
	NORMAL,
	WRATH,
	SLOTH,
	PRIDE,
	GREED
}

var state_card: StateCard = StateCard.NORMAL
var current_state: GameState = GameState.MENU
var current_stage: int = 1
var player_current_hp: int = -1

func _ready() -> void:
	player_current_hp = SaveMangement.get_last_hp()
	if player_current_hp == 0:
		start_new_run()
	EventBus.on_entity_hp_changed.connect(_on_entity_hp_changed)
	EventBus.on_battle_ended.connect(_on_battle_ended)
	
func start_new_run() -> void:
	SaveMangement.reset_run_data()
	state_card = StateCard.NORMAL
	current_stage = 1
	player_current_hp = -1
	current_state = GameState.IN_BATTLE
	
func get_player_starting_hp(default_max_hp: int) -> int:
	if player_current_hp < 0:
		return default_max_hp
		
	return mini(player_current_hp, default_max_hp)
	
func _on_entity_hp_changed(entity: Node, current_hp: int, _max_hp: int) -> void:
	if entity != null and entity.is_in_group("player"):
		player_current_hp = current_hp
		SaveMangement.set_last_hp(current_hp)
		
func _on_battle_ended(player_won: bool) -> void:
	current_state = GameState.VICTORY if player_won else GameState.GAME_OVER
