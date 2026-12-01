extends TurnState

func enter() -> void:
	var action := turn_manager.pending_action
	turn_manager.pending_action = {}
	
	var actor: BaseEntity = action.get("actor")
	var action_type: String = action.get("type", "")
	var target: BaseEntity = action.get("target")
	
	if actor != null and actor.is_alive():
		await _execute_action(actor, action_type, target)
		
	if not turn_manager.player.is_alive() or turn_manager.get_alive_enemies().is_empty():
		transitioned.emit("battle_end")
		return
		
	if turn_manager.current_owner == TurnManager.TurnOwner.PLAYER:
		transitioned.emit("player_turn")
	else:
		turn_manager.active_enemy_index += 1
		transitioned.emit("enemy_turn")
		
func _execute_action(actor: BaseEntity, action_type: String, target: BaseEntity) -> void:
	if actor is PlayerEntity:
		await _execute_player_action(actor, action_type, target)
	elif actor is EnemyEntity:
		await _execute_enemy_action(actor, action_type, target)
		
func _execute_player_action(player: PlayerEntity, action_type: String, target: BaseEntity) -> void:
	match action_type:
		"attack":
			if target == null or not target.is_alive():
				return
			player.play_action_state(EntityStateMachine.State.ATTACK)
			await player.action_animation_finished
			var dealt := target.modify_health(-player.attack)
			await target.action_animation_finished
			await target.on_hit_received(player, dealt)
		"defend":
			player.defend()
			await player.action_animation_finished
		"rage":
			print("rage")
		_:
			var enemy_target := target as EnemyEntity
			if enemy_target == null:
				enemy_target = turn_manager.get_first_alive_enemy()
			if enemy_target != null and enemy_target.is_alive():
				await enemy_target.card_trigger(action_type, player)
				
func _execute_enemy_action(enemy: EnemyEntity, action_type: String, target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
	match action_type:
		"basic":
			await enemy.basic_action(target)
		"skills":
			await enemy.skills_action(target)
