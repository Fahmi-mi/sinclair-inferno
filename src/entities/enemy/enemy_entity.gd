class_name EnemyEntity
extends BaseEntity

var _turn_counter: int = 0

func _ready() -> void:
	if not is_in_group("enemy"):
		add_to_group("enemy")
		
func setup(stats_data: EntityStats = null, starting_hp: int = -1) -> void:
	_turn_counter = 0
	super.setup(stats_data, starting_hp)
	
func decide_action() -> String:
	_turn_counter += 1
	if _turn_counter % 3 == 0:
		return "defend"
		
	return "attack"
