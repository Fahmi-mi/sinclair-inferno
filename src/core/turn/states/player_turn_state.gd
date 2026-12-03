extends TurnState

func handle_player_action(action_type: String, target: BaseEntity) -> void:
	if action_type == "attack" and (target == null or not target.is_alive()):
		return
		
	turn_manager.pending_action = {
		"actor": turn_manager.player,
		"type": action_type,
		"target": target
	}
	transitioned.emit("resolving")
	
func handle_end_turn() -> void:
	turn_manager.end_player_phase()
	turn_manager.begin_enemy_phase()
	transitioned.emit("enemy_turn")
