class_name BaseEntity
extends Node2D

signal action_animation_finished

@export var default_stats: EntityStats

@onready var stats_component: StatsComponent = $StatsComponent
@onready var state_machine: EntityStateMachine = $EntityStateMachine
@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")

var _signals_bound: bool = false

func setup(stats_data: EntityStats = null, starting_hp: int = -1) -> void:
	var active_stats := stats_data if stats_data != null else default_stats
	assert(active_stats != null, "%s requires an EntityStats resource" % name)
	
	_bind_internal_signals()
	
	if animated_sprite != null:
		animated_sprite.sprite_frames = active_stats.sprite_frames
		
	state_machine.bind_sprite(animated_sprite)
	stats_component.initialize(active_stats, starting_hp)
	state_machine.reset_to_idle()
	
func take_damage(raw_damage: int) -> int:
	if not is_alive():
		action_animation_finished.emit.call_deferred()
		return 0
		
	var final_damage := stats_component.take_damage(raw_damage)
	if stats_component.is_alive():
		state_machine.play_state(EntityStateMachine.State.HIT)
	else:
		state_machine.play_state(EntityStateMachine.State.DEAD)
		
	return final_damage
	
func defend() -> void:
	if not is_alive():
		action_animation_finished.emit.call_deferred()
		return
		
	stats_component.apply_defend()
	state_machine.play_state(EntityStateMachine.State.DEFEND)
	
func play_action_state(state: EntityStateMachine.State) -> void:
	state_machine.play_state(state)
	
func reset_turn_modifiers() -> void:
	stats_component.reset_turn_modifiers()
	
func get_attack_power() -> int:
	return stats_component.attack
	
func is_alive() -> bool:
	return stats_component.is_alive()
	
func _bind_internal_signals() -> void:
	if _signals_bound:
		return
		
	_signals_bound = true
	
	stats_component.hp_changed.connect(
		func(current_hp: int, max_hp: int) -> void:
			EventBus.on_entity_hp_changed.emit(self, current_hp, max_hp)
	)
	stats_component.died.connect(
		func() -> void:
			EventBus.on_entity_died.emit(self)
	)
	state_machine.state_changed.connect(
		func(state_name: String) -> void:
			EventBus.on_entity_state_changed.emit(self, state_name)
	)
	state_machine.action_animation_finished.connect(
		func() -> void:
			action_animation_finished.emit()
	)
