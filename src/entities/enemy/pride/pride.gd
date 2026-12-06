class_name Pride
extends EnemyEntity

@export_group("Active Skills")
@export var basic_damage: int = 5
@export var skill_damage: int = 10
@export var skill_cooldown_turns: int = 2

@export_group("Passive Debuff & Regen")
@export_range(0.0, 1.0, 0.05) var passive_dot_chance: float = 0.5
@export var dot_stacks: int = 1
@export var dot_damage_per_stack: int = 3
@export var dot_duration: int = 2
@export var regen_stacks: int = 1
@export var regen_heal_per_stack: int = 4
@export var regen_duration: int = 2

func basic_action(target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
		
	SoundManager.play_enemy_skill("pride", "basic")
	play_action_state(EntityStateMachine.State.ATTACK)
	await action_animation_finished
	await perform_attack_hit(target, basic_damage)
	if not is_alive():
		return
	_apply_random_passive(target)
	EventBus.on_enemy_skill_used.emit(self, "basic")

func skills_action(target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
		
	SoundManager.play_enemy_skill("pride", "skills")
	play_action_state(EntityStateMachine.State.ATTACK)
	await action_animation_finished
	await perform_attack_hit(target, skill_damage)
	if not is_alive():
		return
	var passive_result := _apply_random_passive(target)
	match passive_result:
		StatusDB.ID_POISON:
			if target.is_alive() and target.has_status(StatusDB.ID_POISON) and dot_damage_per_stack > 0:
				target.trigger_status(StatusDB.ID_POISON)
				await target.action_animation_finished
		StatusDB.ID_REGEN:
			trigger_status(StatusDB.ID_REGEN)
	set_cooldown("skills", skill_cooldown_turns)
	EventBus.on_enemy_skill_used.emit(self, "skills")

func card_trigger(card_id: String, target: BaseEntity) -> bool:
	if card_id != "pride":
		return false
		
	if target != null and target.is_alive():
		target.apply_status(StatusDB.ID_POISON, "debuff", dot_stacks, dot_damage_per_stack, dot_duration)
		
	apply_status(StatusDB.ID_REGEN, "buff", regen_stacks, regen_heal_per_stack, regen_duration)
	EventBus.on_enemy_card_triggered.emit(self, card_id)
	return true

func decide_action(player: PlayerEntity = null) -> String:
	_turn_counter += 1
	var has_active_effects := has_status(StatusDB.ID_REGEN) or (player != null and player.has_status(StatusDB.ID_POISON))
	if not is_on_cooldown("skills") and has_active_effects:
		return "skills"
		
	return "basic"

func _apply_random_passive(target: BaseEntity) -> String:
	if randf() < passive_dot_chance:
		if target != null and target.is_alive():
			target.apply_status(StatusDB.ID_POISON, "debuff", dot_stacks, dot_damage_per_stack, dot_duration)
			SoundManager.play_enemy_skill("pride", "passive")
			EventBus.on_enemy_passive_triggered.emit(self, StatusDB.ID_POISON)
			return StatusDB.ID_POISON
		return ""
	else:
		apply_status(StatusDB.ID_REGEN, "buff", regen_stacks, regen_heal_per_stack, regen_duration)
		SoundManager.play_enemy_skill("pride", "passive")
		EventBus.on_enemy_passive_triggered.emit(self, StatusDB.ID_REGEN)
		return StatusDB.ID_REGEN
