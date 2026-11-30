class_name BaseEntity
extends Node2D

#signal action_animation_finished

var entity_data: EntityData
@export var max_hp: int = 20
#@onready var state_machine: EntityStateMachine = get_node_or_null("EntityStateMachine")

#var _signals_bound: bool = false
var current_hp: int
var shield: int = 0

func _ready() -> void:
	if entity_data != null:
		max_hp = entity_data.max_hp
	current_hp = max_hp
	#_bind_internal_signals()

func setup() -> void:
	#_bind_internal_signals()
	#if state_machine != null:
		#state_machine.reset_to_idle()
	EventBus.on_entity_hp_changed.emit(self, current_hp, max_hp)

func modify_health(amount: int) -> void:
	if amount < 0 and shield > 0:
		var incoming_damage := -amount
		var absorbed := mini(shield, incoming_damage)
		shield -= absorbed
		var remaining_damage := incoming_damage - absorbed
		if remaining_damage == 0:
			#play_action_state(EntityStateMachine.State.DEFEND)
			return
		amount = -remaining_damage

	current_hp = clampi(current_hp + amount, 0, max_hp)
	EventBus.on_entity_hp_changed.emit(self, current_hp, max_hp)

	if amount < 0:
		if not is_alive():
			#play_action_state(EntityStateMachine.State.DEAD)
			on_death()
		#else:
			#play_action_state(EntityStateMachine.State.HIT)

func on_death() -> void:
	EventBus.on_entity_died.emit(self)

#func play_action_state(state: EntityStateMachine.State) -> void:
	#if state_machine != null:
		#state_machine.play_state(state)
	#else:
		#action_animation_finished.emit.call_deferred()

func reset_turn_modifiers() -> void:
	pass

func is_alive() -> bool:
	return current_hp > 0

#func _bind_internal_signals() -> void:
	#if _signals_bound or state_machine == null:
		#return
#
	#_signals_bound = true
#
	#state_machine.state_changed.connect(
		#func(state_name: String) -> void:
			#EventBus.on_entity_state_changed.emit(self, state_name)
	#)
	#state_machine.action_animation_finished.connect(
		#func() -> void:
			#action_animation_finished.emit()
	#)
