class_name EnemyEntity
extends BaseEntity

var enemy_name: String = "Enemy"
var _turn_counter: int = 0
var skill_cooldowns: Dictionary = {}

func _ready() -> void:
	if not is_in_group("enemy"):
		add_to_group("enemy")
	super._ready()
	
func setup() -> void:
	skill_cooldowns.clear()
	super.setup()
	
func set_cooldown(skill_id: String, turns: int) -> void:
	if turns > 0:
		skill_cooldowns[skill_id] = turns
		
func is_on_cooldown(skill_id: String) -> bool:
	return int(skill_cooldowns.get(skill_id, 0)) > 0
	
func tick_cooldowns() -> void:
	for skill_id in skill_cooldowns.keys():
		var remaining := int(skill_cooldowns[skill_id]) - 1
		if remaining <= 0:
			skill_cooldowns.erase(skill_id)
		else:
			skill_cooldowns[skill_id] = remaining
			
func on_battle_start() -> void:
	pass
	
func on_turn_start(_player: PlayerEntity) -> void:
	pass
	
func basic_action(_target: BaseEntity) -> void:
	pass
	
func skills_action(_target: BaseEntity) -> void:
	pass
	
func apply_passive() -> void:
	pass
	
func card_trigger(_card_id: String, _target: BaseEntity) -> bool:
	return false
	
func decide_action(_player: PlayerEntity = null) -> String:
	_turn_counter += 1
	var actions := ["basic", "skills"]
	return actions.pick_random()
