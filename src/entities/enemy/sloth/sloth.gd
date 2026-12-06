class_name Sloth
extends EnemyEntity

@export_group("Basic Shield")
@export var basic_shield_amount: int = 20
@export var basic_shield_duration: int = 3

@export_group("Enhance Thorn Skill")
@export var skill_cooldown_turns: int = 2
@export var thorn_enhance_percent: float = 0.2
@export var thorn_enhance_duration: int = 1

@export_group("Thorn Passive")
@export var thorn_base_damage: int = 5
@export var thorn_shield_scale: float = 1.0
@export var thorn_max_cap: int = 25

func basic_action(_target: BaseEntity) -> void:
	add_shield(basic_shield_amount, basic_shield_duration)
	SoundManager.play_enemy_skill("sloth", "basic")
	EventBus.on_enemy_skill_used.emit(self, "basic")
	play_action_state(EntityStateMachine.State.DEFEND)
	await action_animation_finished
	
func skills_action(_target: BaseEntity) -> void:
	var percent_value := int(round(thorn_enhance_percent * 100.0))
	apply_status(StatusDB.ID_THORN_ENHANCE, "buff", 1, percent_value, thorn_enhance_duration)
	set_cooldown("skills", skill_cooldown_turns)
	SoundManager.play_enemy_skill("sloth", "skills")
	EventBus.on_enemy_skill_used.emit(self, "skills")
	play_action_state(EntityStateMachine.State.DEFEND)
	await action_animation_finished

func on_hit_received(attacker: BaseEntity, raw_damage: int) -> void:
	await super.on_hit_received(attacker, raw_damage)
	if not is_alive() or attacker == null or not attacker.is_alive():
		return
		
	var dmg := calculate_thorn_damage()
	if dmg <= 0:
		return
	attacker.modify_health(-dmg)
	SoundManager.play_enemy_skill("sloth", "passive")
	EventBus.on_enemy_passive_triggered.emit(self, "thorn")
	await attacker.action_animation_finished

func card_trigger(card_id: String, target: BaseEntity) -> bool:
	if card_id != "sloth" or target == null or not target.is_alive():
		return false
		
	var dmg := calculate_thorn_damage(true)
	EventBus.on_enemy_card_triggered.emit(self, card_id)
	if dmg > 0:
		target.modify_health(-dmg)
		await target.action_animation_finished
	return true

func decide_action(_player: PlayerEntity = null) -> String:
	_turn_counter += 1
	if shield <= 0:
		return "basic"
		
	if not is_on_cooldown("skills") and not has_status(StatusDB.ID_THORN_ENHANCE):
		return "skills"
		
	return "basic"

func calculate_thorn_damage(force_enhance: bool = false) -> int:
	var raw := float(thorn_base_damage) + float(shield) * thorn_shield_scale
	if force_enhance or has_status(StatusDB.ID_THORN_ENHANCE):
		raw *= (1.0 + thorn_enhance_percent)
		
	return mini(int(round(raw)), thorn_max_cap)
