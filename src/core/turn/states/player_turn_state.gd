extends TurnState

func handle_player_action(action_type: String, target: BaseEntity, card_data: CardData = null) -> void:
	if turn_manager.player != null and turn_manager.player.is_on_cooldown(action_type):
		return
	if action_type == "attack" and (target == null or not target.is_alive()):
		return
		
	turn_manager.pending_action = {
		"actor": turn_manager.player,
		"type": action_type,
		"target": target,
		"card_data": card_data
	}
	transitioned.emit("resolving")
	
func handle_end_turn() -> void:
	turn_manager.end_player_phase()
	turn_manager.begin_enemy_phase()
	transitioned.emit("enemy_turn")
