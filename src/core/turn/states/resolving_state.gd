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
		SoundManager.play_card_sfx(card_data.id, true, false, GameManagement.state_card)
		var skill_card := card_data as SkillCardData
		if skill_card != null:
			GameManagement.state_card = skill_card.enhance_state
			EventBus.on_card_enhance.emit()
		if card_data.trigger_enemy_card and player.is_alive() and enemy_target != null and enemy_target.is_alive():
			await enemy_target.card_trigger(card_data.id, player)
	elif card_data != null:
		SoundManager.play_card_sfx(card_data.id, card_data is SkillCardData, true, GameManagement.state_card)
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
					
	if card_data != null and player.is_alive():
		var active_cooldown := card_data.get_active_cooldown()
		if active_cooldown > 0:
			player.set_cooldown(card_data.id, active_cooldown)
		
	EventBus.on_player_action_finished.emit(action_type, card_data)

func _execute_card_data(player: PlayerEntity, enemy_target: EnemyEntity, card_data: CardData) -> void:
	var enhance_state := GameManagement.state_card
	var apply_effect: EffectData = card_data.get_active_effect()
	if apply_effect != null:
		_apply_card_statuses(player, apply_effect.self_statuses)
		
		var dealt := 0
		if apply_effect.damage > 0 and enemy_target != null and enemy_target.is_alive():
			player.play_action_state(EntityStateMachine.State.ATTACK)
			await player.action_animation_finished
			dealt = await player.perform_attack_hit(enemy_target, apply_effect.damage)
			
		if apply_effect.lifesteal_percent > 0 and dealt > 0 and player.is_alive():
			var lifesteal_heal := int(round(float(dealt) * float(apply_effect.lifesteal_percent) / 100.0))
			if lifesteal_heal > 0:
				player.modify_health(lifesteal_heal)
				
		if apply_effect.shield > 0 and player.is_alive():
			player.add_shield(apply_effect.shield, apply_effect.shield_duration)
			if apply_effect.damage <= 0:
				player.play_action_state(EntityStateMachine.State.DEFEND)
				await player.action_animation_finished
				
		if apply_effect.heal > 0 and player.is_alive():
			player.modify_health(apply_effect.heal)
			
		if player.is_alive() and enemy_target != null and enemy_target.is_alive():
			_apply_card_statuses(enemy_target, apply_effect.enemy_statuses)
			
	if player.is_alive():
		await _execute_special_card_effect(player, enemy_target, card_data.id, enhance_state)

func _execute_special_card_effect(
	player: PlayerEntity,
	enemy_target: EnemyEntity,
	card_id: String,
	enhance_state: GameManagement.StateCard
) -> void:
	match [card_id, enhance_state]:
		["shield", GameManagement.StateCard.WRATH]:
			if player.shield > 0 and enemy_target != null and enemy_target.is_alive():
				var shield_dmg := player.shield
				player.play_action_state(EntityStateMachine.State.ATTACK)
				await player.action_animation_finished
				await player.perform_attack_hit(enemy_target, shield_dmg)
		["shield", GameManagement.StateCard.GREED]:
			if enemy_target != null and enemy_target.shield > 0:
				player.modify_health(enemy_target.shield)
		["shield", GameManagement.StateCard.PRIDE]:
			if player.shield > 0 and enemy_target != null and enemy_target.is_alive():
				enemy_target.apply_status(StatusDB.ID_POISON, "", 1, player.shield)
		["empower", GameManagement.StateCard.WRATH]:
			player.next_attack_bonus_damage += 15
			player.set_cooldown("attack", 0)
		["empower", GameManagement.StateCard.SLOTH]:
			var hp_shield := int(round(float(player.current_hp) * 0.5))
			if hp_shield > 0:
				player.add_shield(hp_shield, 1)
				player.play_action_state(EntityStateMachine.State.DEFEND)
				await player.action_animation_finished
		["empower", GameManagement.StateCard.GREED]:
			for _i in range(2):
				if player.is_alive():
					player.modify_health(15)
			var chance := 0.4
			while chance > 0.0001 and randf() < chance and player.is_alive():
				SoundManager.play_card_sfx("empower_greed_repeat", false, true, enhance_state, false)
				player.modify_health(12)
				chance -= 0.2
		["empower", GameManagement.StateCard.PRIDE]:
			player.remove_status(StatusDB.ID_POISON)
		["wrath", GameManagement.StateCard.SLOTH]:
			if player.shield > 0:
				player.add_shield(player.shield, 3)
			player.play_action_state(EntityStateMachine.State.DEFEND)
			await player.action_animation_finished
		["sloth", GameManagement.StateCard.WRATH]:
			if enemy_target != null and enemy_target.is_alive() and enemy_target.get_status_total_value(StatusDB.ID_POISON) > 0:
				enemy_target.trigger_status(StatusDB.ID_POISON)
				await enemy_target.action_animation_finished
		["sloth", GameManagement.StateCard.GREED]:
			if enemy_target != null:
				var poison_heal := enemy_target.get_status_stacks(StatusDB.ID_POISON) * 5
				if poison_heal > 0:
					player.modify_health(poison_heal)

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
