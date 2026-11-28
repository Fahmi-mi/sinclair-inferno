extends TurnState

@export var turn_step_delay: float = 0.5

func enter() -> void:
	if turn_step_delay > 0.0:
		await get_tree().create_timer(turn_step_delay).timeout
		if not is_inside_tree() or turn_manager.state_machine.current_state != self:
			return
			
	var enemies := turn_manager.enemies
	while turn_manager.active_enemy_index < enemies.size():
		var enemy := enemies[turn_manager.active_enemy_index]
		if enemy != null and enemy.is_alive():
			var chosen_action := enemy.decide_action()
			turn_manager.pending_action = {
				"actor": enemy,
				"type": chosen_action,
				"target": turn_manager.player
			}
			transitioned.emit("resolving")
			return
		turn_manager.active_enemy_index += 1
		
	turn_manager.begin_player_phase()
	transitioned.emit("player_turn")
