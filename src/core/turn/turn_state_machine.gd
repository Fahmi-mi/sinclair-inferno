class_name TurnStateMachine
extends Node

@export var initial_state: TurnState

var current_state: TurnState
var states: Dictionary = {}

func init(manager: TurnManager) -> void:
	states.clear()
	for child in get_children():
		if child is TurnState:
			states[child.name.to_lower()] = child
			child.turn_manager = manager
			if not child.transitioned.is_connected(_on_state_transitioned):
				child.transitioned.connect(_on_state_transitioned)
				
	if initial_state != null:
		current_state = initial_state
		current_state.enter()
		
func transition_to(state_name: String) -> void:
	var target_state: TurnState = states.get(state_name.to_lower())
	if target_state == null:
		push_warning("TurnState not found: %s" % state_name)
		return
		
	if current_state != null:
		current_state.exit()
		
	current_state = target_state
	current_state.enter()
	
func _on_state_transitioned(next_state_name: String) -> void:
	transition_to(next_state_name)
