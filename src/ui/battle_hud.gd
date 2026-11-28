extends Control

signal attack_pressed
signal defend_pressed
signal end_turn_pressed
signal continue_pressed

@onready var enemy_name_label: Label = $EnemyBarContainer/EnemyNameLabel
@onready var enemy_hp_bar: ProgressBar = $EnemyBarContainer/EnemyHpBar
@onready var player_hp_bar: ProgressBar = $PlayerHpContainer/PlayerHpBar
@onready var state_debug_label: Label = $PlayerHpContainer/StateDebugLabel
@onready var turn_label: Label = $TurnLabel
@onready var attack_button: Button = $ActionBar/AttackButton
@onready var defend_button: Button = $ActionBar/DefendButton
@onready var end_turn_button: Button = $EndTurnButton
@onready var result_panel: PanelContainer = $ResultPanel
@onready var result_label: Label = $ResultPanel/VBoxContainer/ResultLabel
@onready var continue_button: Button = $ResultPanel/VBoxContainer/ContinueButton

var _player_state: String = "idle"
var _enemy_state: String = "idle"
var _player_hp_text: String = "0/0"
var _enemy_hp_text: String = "0/0"

func _ready() -> void:
	result_panel.visible = false
	
	attack_button.pressed.connect(func() -> void: attack_pressed.emit())
	defend_button.pressed.connect(func() -> void: defend_pressed.emit())
	end_turn_button.pressed.connect(func() -> void: end_turn_pressed.emit())
	continue_button.pressed.connect(func() -> void: continue_pressed.emit())
	
	EventBus.on_turn_started.connect(_on_turn_started)
	EventBus.on_entity_hp_changed.connect(_on_entity_hp_changed)
	EventBus.on_entity_state_changed.connect(_on_entity_state_changed)
	EventBus.on_battle_ended.connect(_on_battle_ended)
	
func set_enemy_name(enemy_name: String) -> void:
	enemy_name_label.text = enemy_name
	
func _on_turn_started(is_player_turn: bool) -> void:
	turn_label.text = "Player Turn" if is_player_turn else "Enemy Turn"
	_set_actions_enabled(is_player_turn)
	
func _on_entity_hp_changed(entity: Node, current_hp: int, max_hp: int) -> void:
	if entity.is_in_group("player"):
		player_hp_bar.max_value = max_hp
		player_hp_bar.value = current_hp
		_player_hp_text = "%d/%d" % [current_hp, max_hp]
	elif entity.is_in_group("enemy"):
		enemy_hp_bar.max_value = max_hp
		enemy_hp_bar.value = current_hp
		_enemy_hp_text = "%d/%d" % [current_hp, max_hp]
	_refresh_debug_label()
		
func _on_entity_state_changed(entity: Node, state_name: String) -> void:
	if entity.is_in_group("player"):
		_player_state = state_name
	elif entity.is_in_group("enemy"):
		_enemy_state = state_name
	_refresh_debug_label()
	
func _refresh_debug_label() -> void:
	state_debug_label.text = "Sinclair: %s [%s] | Enemy: %s [%s]" % [
		_player_hp_text, _player_state, _enemy_hp_text, _enemy_state
	]
	
func _on_battle_ended(player_won: bool) -> void:
	_set_actions_enabled(false)
	result_panel.visible = true
	result_label.text = "Stage Clear!" if player_won else "Defeated..."
	continue_button.text = "Next Stage" if player_won else "Retry"
	
func _set_actions_enabled(enabled: bool) -> void:
	attack_button.disabled = not enabled
	defend_button.disabled = not enabled
	end_turn_button.disabled = not enabled
