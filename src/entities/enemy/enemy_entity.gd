class_name EnemyEntity
extends BaseEntity

var enemy_name: String = "Enemy"
var _turn_counter: int = 0

func _ready() -> void:
	if not is_in_group("enemy"):
		add_to_group("enemy")
	super._ready()
	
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
