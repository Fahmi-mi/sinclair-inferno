class_name TurnState
extends Node

signal transitioned(next_state_name: String)

var turn_manager: TurnManager

func enter() -> void:
	pass
	
func exit() -> void:
	pass
	
func handle_player_action(_action_type: String, _target: BaseEntity) -> void:
	pass
	
func handle_end_turn() -> void:
	pass
