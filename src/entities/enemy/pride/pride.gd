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
		
	play_action_state(EntityStateMachine.State.ATTACK)
	await action_animation_finished
	target.modify_health(-basic_damage)
	await target.action_animation_finished
	_apply_random_passive(target)
	EventBus.on_enemy_skill_used.emit(self, "basic")
	
func skills_action(target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
		
	play_action_state(EntityStateMachine.State.ATTACK)
	await action_animation_finished
	target.modify_health(-skill_damage)
	await target.action_animation_finished
	var passive_result := _apply_random_passive(target)
	match passive_result:
		"dot":
			if target.has_status("dot") and dot_damage_per_stack > 0:
				target.trigger_status("dot")
				await target.action_animation_finished
		"regen":
			trigger_status("regen")
	set_cooldown("skills", skill_cooldown_turns)
	EventBus.on_enemy_skill_used.emit(self, "skills")
	
func card_trigger(card_id: String, target: BaseEntity) -> bool:
	if card_id != "pride":
		return false
		
	if target != null and target.is_alive():
		target.apply_status("dot", "debuff", dot_stacks, dot_damage_per_stack, dot_duration)
		
	apply_status("regen", "buff", regen_stacks, regen_heal_per_stack, regen_duration)
	EventBus.on_enemy_card_triggered.emit(self, card_id)
	return true
	
func decide_action(player: PlayerEntity = null) -> String:
	_turn_counter += 1
	var has_active_effects := has_status("regen") or (player != null and player.has_status("dot"))
	if not is_on_cooldown("skills") and has_active_effects:
		return "skills"
		
	return "basic"
	
func _apply_random_passive(target: BaseEntity) -> String:
	if randf() < passive_dot_chance:
		if target != null and target.is_alive():
			target.apply_status("dot", "debuff", dot_stacks, dot_damage_per_stack, dot_duration)
			EventBus.on_enemy_passive_triggered.emit(self, "dot")
			return "dot"
		return ""
	else:
		apply_status("regen", "buff", regen_stacks, regen_heal_per_stack, regen_duration)
		EventBus.on_enemy_passive_triggered.emit(self, "regen")
		return "regen"
