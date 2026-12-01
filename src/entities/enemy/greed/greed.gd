class_name Greed
extends EnemyEntity

@export_group("Passive Implement")
@export var chance_chain = 0.2
@export var damage: int = 5
@export var decrease_chance = 0.04 

@export_group("Skills")
@export var skill_cooldown_turns: int = 2

var is_chain_attack: bool = false
var active_target: BaseEntity

func _ready() -> void:
	super._ready()
	
func basic_action(target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
	is_chain_attack = false
	active_target = target
	
	play_action_state(EntityStateMachine.State.ATTACK)
	print("Greed basic", damage)
	await action_animation_finished
	target.modify_health(-damage)
	await target.action_animation_finished
	self.modify_health(0.8 * damage)
	apply_passive()
	EventBus.on_enemy_skill_used.emit(self, "basic")
	
	
func skills_action(target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
	is_chain_attack = false
	self.modify_health(30)
	print("Greed Skills")
	set_cooldown("skills", skill_cooldown_turns)
	EventBus.on_enemy_skill_used.emit(self, "skills")
	play_action_state(EntityStateMachine.State.ATTACK)
	await action_animation_finished

func decide_action(_player: PlayerEntity = null) -> String:
	if is_on_cooldown("skills"):
		_turn_counter += 1
		return "basic"
	return super.decide_action()

func apply_passive() -> void:
	if active_target == null or not active_target.is_alive():
		return
	var attempt_chance = randf()
	if attempt_chance <= chance_chain:
		self.basic_action(active_target)
		chance_chain -= decrease_chance
		is_chain_attack = true
	

func card_trigger(_card_id: String, _target: BaseEntity) -> bool:
	if _card_id != "greed":
		return false
	chance_chain = 0.4
	EventBus.on_enemy_card_triggered.emit(self, _card_id)
	return true
