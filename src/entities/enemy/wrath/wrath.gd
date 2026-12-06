class_name Wrath
extends EnemyEntity

@export_group("Passive Implement")
@export var percentage_hp = 0.9
@export var max_damage = 50
@export var base_dmg: int = 25

@export_group("Skills")
@export var skill_cooldown_turns: int = 2

var dmg:int = base_dmg

func _ready() -> void:
	super._ready()
	
func basic_action(target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
	SoundManager.play_enemy_skill("wrath", "basic")
	play_action_state(EntityStateMachine.State.ATTACK)
	print("Wrath basic", dmg)
	await action_animation_finished
	await perform_attack_hit(target, dmg)
	EventBus.on_enemy_skill_used.emit(self, "basic")

func skills_action(target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
	var consuming_health = current_hp * 0.1
	current_hp -= consuming_health
	apply_passive()
	print("Wrath Skills ", dmg)
	SoundManager.play_enemy_skill("wrath", "skills")
	play_action_state(EntityStateMachine.State.ATTACK)
	await action_animation_finished
	await perform_attack_hit(target, maxi(30, dmg))
	set_cooldown("skills", skill_cooldown_turns)
	EventBus.on_enemy_skill_used.emit(self, "skills")

func apply_passive() -> void:
	var upper_boundary_hp = percentage_hp * max_hp
	var percentage_increase = mini((max_hp - current_hp), upper_boundary_hp) / upper_boundary_hp
	var updated_dmg = percentage_increase * max_damage
	dmg = clampi(base_dmg, updated_dmg, max_damage)

func decide_action(_player: PlayerEntity = null) -> String:
	apply_passive()
	if dmg == max_damage or is_on_cooldown("skills"):
		_turn_counter += 1
		return "basic"
	return super.decide_action()

func card_trigger(_card_id: String, _target: BaseEntity) -> bool:
	if _card_id != "wrath":
		return false
	current_hp += 50
	EventBus.on_enemy_card_triggered.emit(self, _card_id)
	return true
