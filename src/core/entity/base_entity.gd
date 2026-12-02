class_name BaseEntity
extends Node2D

signal action_animation_finished

var entity_data: EntityData
@export var max_hp: int = 20
@onready var state_machine: EntityStateMachine = get_node_or_null("EntityStateMachine")
@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")

var _signals_bound: bool = false
var current_hp: int
var shield: int = 0
var shield_duration: int = 0
var active_statuses: Dictionary = {}
var cooldowns: Dictionary = {}

func _ready() -> void:
	if entity_data != null:
		max_hp = entity_data.max_hp
	current_hp = max_hp
	_bind_internal_signals()
	
func setup() -> void:
	cooldowns.clear()
	_bind_internal_signals()
	if state_machine != null:
		state_machine.bind_sprite(animated_sprite)
		state_machine.reset_to_idle()
	EventBus.on_entity_hp_changed.emit(self, current_hp, max_hp)
	EventBus.on_entity_shield_changed.emit(self, shield)
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	
func add_shield(amount: int, duration: int = 1) -> void:
	if amount <= 0:
		return
	shield += amount
	if duration < 0 or shield_duration < 0:
		shield_duration = -1
	else:
		shield_duration = maxi(shield_duration, duration)
	EventBus.on_entity_shield_changed.emit(self, shield)
	
func clear_shield() -> void:
	if shield == 0 and shield_duration == 0:
		return
	shield = 0
	shield_duration = 0
	EventBus.on_entity_shield_changed.emit(self, shield)
	
func modify_health(amount: int) -> int:
	if not is_alive() and amount < 0:
		action_animation_finished.emit.call_deferred()
		return 0
		
	if amount < 0 and shield > 0:
		var incoming_damage := -amount
		var absorbed := mini(shield, incoming_damage)
		shield -= absorbed
		EventBus.on_entity_shield_changed.emit(self, shield)
		var remaining_damage := incoming_damage - absorbed
		if remaining_damage == 0:
			play_action_state(EntityStateMachine.State.DEFEND)
			return 0
		amount = -remaining_damage
		
	var prev_hp := current_hp
	current_hp = clampi(current_hp + amount, 0, max_hp)
	EventBus.on_entity_hp_changed.emit(self, current_hp, max_hp)
	
	if amount < 0 and not is_alive():
		play_action_state(EntityStateMachine.State.DEAD)
		on_death()
	elif amount < 0:
		play_action_state(EntityStateMachine.State.HIT)
		
	return maxi(0, prev_hp - current_hp)
	
func on_death() -> void:
	EventBus.on_entity_died.emit(self)
	
func play_action_state(state: EntityStateMachine.State) -> void:
	if state_machine != null:
		state_machine.play_state(state)
	else:
		action_animation_finished.emit.call_deferred()
		
func reset_turn_modifiers() -> void:
	if shield > 0 and shield_duration > 0:
		shield_duration -= 1
		if shield_duration <= 0:
			clear_shield()
			
func apply_status(status_id: String, status_type: String, stacks: int, value_per_stack: int, duration: int) -> void:
	if not is_alive() or stacks <= 0:
		return
		
	if active_statuses.has(status_id):
		var entry: Dictionary = active_statuses[status_id]
		entry["stacks"] = int(entry["stacks"]) + stacks
		entry["value_per_stack"] = value_per_stack
		entry["duration"] = duration
	else:
		active_statuses[status_id] = {
			"type": status_type,
			"stacks": stacks,
			"value_per_stack": value_per_stack,
			"duration": duration
		}
		
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	
func clear_statuses() -> void:
	if active_statuses.is_empty():
		return
	active_statuses.clear()
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	
func has_status(status_id: String) -> bool:
	return active_statuses.has(status_id) and int(active_statuses[status_id].get("stacks", 0)) > 0
	
func get_status_stacks(status_id: String) -> int:
	if not active_statuses.has(status_id):
		return 0
	return int(active_statuses[status_id].get("stacks", 0))
	
func trigger_status(status_id: String) -> void:
	if not is_alive() or not active_statuses.has(status_id):
		return
		
	var entry: Dictionary = active_statuses[status_id]
	var total_value := int(entry["stacks"]) * int(entry["value_per_stack"])
	match status_id:
		"dot":
			modify_health(-total_value)
		"regen":
			modify_health(total_value)
			
func trigger_all_periodic_statuses() -> void:
	for status_id in ["dot", "regen"]:
		if active_statuses.has(status_id) and is_alive():
			trigger_status(status_id)
			
func process_turn_statuses() -> void:
	trigger_all_periodic_statuses()
	if not is_alive():
		return
		
	var changed := false
	for status_id in active_statuses.keys():
		var entry: Dictionary = active_statuses[status_id]
		var duration := int(entry.get("duration", -1))
		if duration > 0:
			duration -= 1
			if duration <= 0:
				active_statuses.erase(status_id)
			else:
				entry["duration"] = duration
			changed = true
			
	if changed:
		EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
		
func on_hit_received(_attacker: BaseEntity, _raw_damage: int) -> void:
	#SoundManager.player_take_damage()
	pass

func set_cooldown(cooldown_id: String, turns: int) -> void:
	if turns > 0:
		cooldowns[cooldown_id] = turns
	else:
		cooldowns.erase(cooldown_id)

func get_cooldown(cooldown_id: String) -> int:
	return int(cooldowns.get(cooldown_id, 0))

func is_on_cooldown(cooldown_id: String) -> bool:
	return get_cooldown(cooldown_id) > 0

func tick_cooldowns() -> void:
	for cooldown_id in cooldowns.keys():
		var remaining := int(cooldowns[cooldown_id]) - 1
		if remaining <= 0:
			cooldowns.erase(cooldown_id)
		else:
			cooldowns[cooldown_id] = remaining

func is_alive() -> bool:
	return current_hp > 0
	
func _bind_internal_signals() -> void:
	if _signals_bound or state_machine == null:
		return
		
	_signals_bound = true
	
	state_machine.state_changed.connect(
		func(state_name: String) -> void:
			EventBus.on_entity_state_changed.emit(self, state_name)
	)
	state_machine.action_animation_finished.connect(
		func() -> void:
			action_animation_finished.emit()
	)
