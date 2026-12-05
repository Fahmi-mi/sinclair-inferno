extends Control

signal continue_pressed

@export var status_effect_scene: PackedScene = preload("res://src/ui/enemy_status_effect.tscn")

@onready var enemy_name_label: Label = %EnemyNameLabel
@onready var enemy_hp_bar: ProgressBar = $EnemyBarContainer/EnemyHpBar
@onready var enemy_shield_bar: ProgressBar = $EnemyBarContainer/EnemyHpBar/EnemyShieldBar
@onready var enemy_status_container: HBoxContainer = $EnemyBarContainer/HBoxContainer/MarginContainer/EnemyEffectIconContainer
@onready var player_hp_bar: ProgressBar = $PlayerHpContainer/PlayerHpBar
@onready var player_shield_bar: ProgressBar = $PlayerHpContainer/PlayerHpBar/PlayerShieldBar
@onready var player_status_container: HBoxContainer = $PlayerHpContainer/PlayerStatusEffectContainer
@onready var state_debug_label: Label = $PlayerHpContainer/StateDebugLabel
@onready var turn_label: Label = $TurnLabel
@onready var card_manager: CardManager = $ActionBar
@onready var end_turn_button: Button = $EndTurnButton
@onready var result_panel: PanelContainer = $ResultPanel
@onready var result_label: Label = $ResultPanel/VBoxContainer/ResultLabel
@onready var continue_button: Button = $ResultPanel/VBoxContainer/ContinueButton

@onready var animation_player: AnimationPlayer = $AnimationPlayer


var _player_state: String = "idle"
var _enemy_state: String = "idle"
var _player_hp_text: String = "0/0"
var _enemy_hp_text: String = "0/0"

func _ready() -> void:
	animation_player.play("A_GameEntered")
	animation_player.seek(0.01, true)
	animation_player.pause()
	
	EventBus.on_game_entered.connect(_on_game_entered)
	
	result_panel.visible = false
	enemy_shield_bar.visible = false
	player_shield_bar.visible = false
	_clear_container(enemy_status_container)
	_clear_container(player_status_container)
	
	end_turn_button.pressed.connect(func() -> void: EventBus.on_end_turn_requested.emit())
	continue_button.pressed.connect(func() -> void: continue_pressed.emit())
	
	EventBus.on_turn_started.connect(_on_turn_started)
	EventBus.on_entity_hp_changed.connect(_on_entity_hp_changed)
	EventBus.on_entity_shield_changed.connect(_on_entity_shield_changed)
	EventBus.on_entity_state_changed.connect(_on_entity_state_changed)
	EventBus.on_entity_statuses_changed.connect(_on_entity_statuses_changed)
	EventBus.on_battle_ended.connect(_on_battle_ended)
	
func set_enemy_name(enemy_name: String) -> void:
	enemy_name_label.text = enemy_name
	
func _on_turn_started(is_player_turn: bool) -> void:
	turn_label.text = "Player Turn" if is_player_turn else "Enemy Turn"
	_set_actions_enabled(is_player_turn)
	
func _on_entity_hp_changed(entity: Node, current_hp: int, max_hp: int) -> void:
	if entity == null:
		return
	print("Ganti Darah")
	if entity.is_in_group("player"):
		player_hp_bar.max_value = max_hp
		player_hp_bar.value = current_hp
		player_shield_bar.max_value = max_hp
		_player_hp_text = "%d/%d" % [current_hp, max_hp]
	elif entity.is_in_group("enemy"):
		enemy_hp_bar.max_value = max_hp
		enemy_hp_bar.value = current_hp
		enemy_shield_bar.max_value = max_hp
		_enemy_hp_text = "%d/%d" % [current_hp, max_hp]
	_refresh_debug_label()

func _on_entity_shield_changed(entity: Node, current_shield: int) -> void:
	var shield_bar := _get_shield_bar(entity)
	if shield_bar == null:
		return
	if "max_hp" in entity and int(entity.max_hp) > 0:
		shield_bar.max_value = int(entity.max_hp)
	shield_bar.value = maxi(0, current_shield)
	shield_bar.visible = current_shield > 0

func _get_shield_bar(entity: Node) -> ProgressBar:
	if entity == null:
		return null
	if entity.is_in_group("player"):
		return player_shield_bar
	if entity.is_in_group("enemy"):
		return enemy_shield_bar
	return null
		
func _on_entity_state_changed(entity: Node, state_name: String) -> void:
	if entity.is_in_group("player"):
		_player_state = state_name
	elif entity.is_in_group("enemy"):
		_enemy_state = state_name
	_refresh_debug_label()

func _on_entity_statuses_changed(entity: Node, statuses: Dictionary) -> void:
	var target_container: HBoxContainer = null
	if entity.is_in_group("player"):
		target_container = player_status_container
	elif entity.is_in_group("enemy"):
		target_container = enemy_status_container
	if target_container == null:
		return
		
	_clear_container(target_container)
	if status_effect_scene == null:
		return
		
	for status_id in statuses.keys():
		var icon := status_effect_scene.instantiate()
		if icon is Control:
			icon.custom_minimum_size = Vector2(22, 22)
			icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		target_container.add_child(icon)
		if icon.has_method("setup"):
			icon.setup(str(status_id), statuses[status_id])

func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child in container.get_children():
		child.queue_free()

func _refresh_debug_label() -> void:
	state_debug_label.text = "Sinclair: %s [%s] | Enemy: %s [%s]" % [
		_player_hp_text, _player_state, _enemy_hp_text, _enemy_state
	]
	
func _on_battle_ended(player_won: bool) -> void:
	animation_player.play_backwards("A_GameEntered")
	#_set_actions_enabled(false)
	#result_panel.visible = true
	#result_label.text = "Stage Clear!" if player_won else "Defeated..."
	#continue_button.text = "Next Stage" if player_won else "Retry"

func _on_game_entered():
	animation_player.play()
	
func _set_actions_enabled(enabled: bool) -> void:
	card_manager.set_cards_enabled(enabled)
	end_turn_button.disabled = not enabled
