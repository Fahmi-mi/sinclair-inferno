extends TurnState

func enter() -> void:
	var action := turn_manager.pending_action
	turn_manager.pending_action = {}
	
	var actor: BaseEntity = action.get("actor")
	var action_type: String = action.get("type", "")
	var target: BaseEntity = action.get("target")
	var card_data: CardData = action.get("card_data")
	
	if actor != null and actor.is_alive():
		await _execute_action(actor, action_type, target, card_data)
		
	if not turn_manager.player.is_alive() or turn_manager.get_alive_enemies().is_empty():
		transitioned.emit("battle_end")
		return
		
	if turn_manager.current_owner == TurnManager.TurnOwner.PLAYER:
		transitioned.emit("player_turn")
	else:
		turn_manager.active_enemy_index += 1
		transitioned.emit("enemy_turn")

func _execute_action(actor: BaseEntity, action_type: String, target: BaseEntity, card_data: CardData = null) -> void:
	if actor is PlayerEntity:
		await _execute_player_action(actor, action_type, target, card_data)
	elif actor is EnemyEntity:
		await _execute_enemy_action(actor, action_type, target)

func _execute_player_action(player: PlayerEntity, action_type: String, target: BaseEntity, card_data: CardData = null) -> void:
	var enemy_target := target as EnemyEntity
	if enemy_target == null:
		enemy_target = turn_manager.get_first_alive_enemy()
		
	if card_data != null and card_data.is_in_enhance_mode():
		var skill_card := card_data as SkillCardData
		if skill_card != null:
			GameManagement.state_card = skill_card.enhance_state
			EventBus.on_card_enhance.emit()
		if card_data.trigger_enemy_card and player.is_alive() and enemy_target != null and enemy_target.is_alive():
			await enemy_target.card_trigger(card_data.id, player)
	elif card_data != null and card_data.has_configured_effects():
		var was_enhanced := GameManagement.state_card != GameManagement.StateCard.NORMAL
		await _execute_card_data(player, enemy_target, card_data)
		if was_enhanced:
			GameManagement.state_card = GameManagement.StateCard.NORMAL
			EventBus.on_card_enhance.emit()
	else:
		match action_type:
			"rage":
				print("rage")
			_:
				if enemy_target != null and enemy_target.is_alive():
					await enemy_target.card_trigger(action_type, player)
					
	if card_data != null and card_data.cooldown_turns > 0 and player.is_alive():
		player.set_cooldown(card_data.id, card_data.cooldown_turns)

func _execute_card_data(player: PlayerEntity, enemy_target: EnemyEntity, card_data: CardData) -> void:
	var apply_effect: EffectData = card_data.get_active_effect()
	if apply_effect != null:
		_apply_card_statuses(player, apply_effect.self_statuses)
		
		var raw_damage := apply_effect.damage
		if raw_damage > 0 and enemy_target != null and enemy_target.is_alive():
			player.play_action_state(EntityStateMachine.State.ATTACK)
			await player.action_animation_finished
			await player.perform_attack_hit(enemy_target, raw_damage)
			
		if apply_effect.shield > 0 and player.is_alive():
			player.add_shield(apply_effect.shield, 1)
			if raw_damage <= 0:
				player.play_action_state(EntityStateMachine.State.DEFEND)
				await player.action_animation_finished
				
		if apply_effect.heal > 0 and player.is_alive():
			player.modify_health(apply_effect.heal)
			
		if player.is_alive() and enemy_target != null and enemy_target.is_alive():
			_apply_card_statuses(enemy_target, apply_effect.enemy_statuses)
		
	if card_data.trigger_enemy_card and player.is_alive() and enemy_target != null and enemy_target.is_alive():
		await enemy_target.card_trigger(card_data.id, player)

func _apply_card_statuses(recipient: BaseEntity, entries: Array[CardStatusEntry]) -> void:
	if recipient == null or not recipient.is_alive():
		return
	for entry in entries:
		if entry != null and not entry.status_id.is_empty():
			recipient.apply_status(
				entry.status_id,
				"",
				entry.stacks,
				entry.value_override,
				entry.duration_override
			)
				
func _execute_enemy_action(enemy: EnemyEntity, action_type: String, target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
	match action_type:
		"basic":
			await enemy.basic_action(target)
		"skills":
			await enemy.skills_action(target)
